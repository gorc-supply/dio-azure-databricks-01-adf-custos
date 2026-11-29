# 05_cost_report: custo do mês (grupo e assinatura) via Cost Management, budgets e export do template do grupo.
# Os dados de custo atrasam várias horas: zero logo após o deploy é esperado.
# Uso: .\scripts\powershell\05_cost_report.ps1
. "$PSScriptRoot\_common.ps1"
Assert-Subscription

$rgScope  = "/subscriptions/$SubId/resourceGroups/$RgName"
$subScope = "/subscriptions/$SubId"
$body = Join-Path $env:TEMP 'dio-cost-query-by-service.json'
Write-Utf8NoBom $body '{"type":"ActualCost","timeframe":"MonthToDate","dataset":{"granularity":"None","aggregation":{"totalCost":{"name":"Cost","function":"Sum"}},"grouping":[{"type":"Dimension","name":"ServiceName"}]}}'

function Get-CostLines([string]$Scope) {
  $raw = & az rest --method post --url "https://management.azure.com$Scope/providers/Microsoft.CostManagement/query?api-version=2025-03-01" --body "@$body" -o json 2>$null
  if ($LASTEXITCODE -ne 0 -or -not $raw) { $global:LASTEXITCODE = 0; return @('  (consulta indisponível)') }
  $rows = (($raw | Out-String) | ConvertFrom-Json).properties.rows
  if (-not $rows) { return @('  (sem linhas de custo ainda)') }
  return $rows | ForEach-Object { '  {0,-35} {1,12:N4} {2}' -f $_[1], [double]$_[0], $_[2] }
}

$lines = @('Relatório de custo (ActualCost, mês corrente até hoje)', "Gerado em: $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ'))",
           'Observação: Cost Management atualiza com atraso de várias horas; zero logo após o deploy é esperado.', '',
           "== Grupo de recursos $RgName ==") + (Get-CostLines $rgScope) + @('', '== Assinatura ==') + (Get-CostLines $subScope) + @('', '== Budgets ==')
foreach ($pair in @(@($rgScope, $BudgetRgName), @($subScope, $BudgetSubName))) {
  $b = & az rest --method get --url "https://management.azure.com$($pair[0])/providers/Microsoft.Consumption/budgets/$($pair[1])?api-version=2024-08-01" -o json 2>$null
  if ($LASTEXITCODE -eq 0 -and $b) {
    $o = ($b | Out-String) | ConvertFrom-Json
    $spend = if ($o.properties.PSObject.Properties['currentSpend'] -and $o.properties.currentSpend) { "$($o.properties.currentSpend.amount) $($o.properties.currentSpend.unit)" } else { 'n/d' }
    $lines += ('  {0,-30} limite={1} gasto_atual={2}' -f $o.name, $o.properties.amount, $spend)
  } else { $global:LASTEXITCODE = 0; $lines += "  $($pair[1]): não encontrado" }
}
$lines | Write-Host
Save-Evidence ('05-custos-' + (Get-Date).ToUniversalTime().ToString('yyyyMMdd-HHmm') + '.txt') ($lines -join "`n")

$exportDir = Join-Path $RepoRoot 'infra\exported'
New-Item -ItemType Directory -Force -Path $exportDir | Out-Null
Write-Info 'Exportando template do grupo (az group export)...'
$exp = & az group export --name $RgName 2>$null
if ($LASTEXITCODE -eq 0 -and $exp) {
  Write-Utf8NoBom (Join-Path $exportDir 'rg-export.json') (ConvertTo-Sanitized ($exp | Out-String))
  Write-Ok 'Template exportado (sanitizado): infra/exported/rg-export.json'
} else { Write-Warn2 'Falha no export. Use o portal: Grupo > Exportar modelo.' }
Write-Ok 'Relatório pronto. Revise evidencias/ e infra/exported/ e rode bash scripts/check-secrets.sh antes do commit.'
