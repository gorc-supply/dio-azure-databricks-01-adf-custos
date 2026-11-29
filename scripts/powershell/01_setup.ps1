# 01_setup: confere a assinatura, registra providers e instala a extensão datafactory. Não cria recursos.
# Uso: .\scripts\powershell\01_setup.ps1
. "$PSScriptRoot\_common.ps1"
Assert-Subscription

$providers = 'Microsoft.DataFactory','Microsoft.Insights','Microsoft.AlertsManagement','Microsoft.Consumption','Microsoft.CostManagement','Microsoft.Portal','Microsoft.CloudShell'
foreach ($p in $providers) {
  $state = & az provider show --namespace $p --query registrationState -o tsv 2>$null
  if ($state -eq 'Registered') { Write-Ok "${p}: Registered" }
  else {
    Write-Info "${p}: $state -> registrando"
    Invoke-Az provider register --namespace $p --wait --only-show-errors | Out-Null
    Write-Ok "${p}: Registered"
  }
}

& az extension show --name datafactory -o none 2>$null
if ($LASTEXITCODE -eq 0) { Write-Ok 'Extensão datafactory já instalada' }
else { Invoke-Az extension add --name datafactory --only-show-errors | Out-Null; Write-Ok 'Extensão datafactory instalada' }

# Moeda de cobrança (o corpo vai por arquivo: o PowerShell 5.1 estraga aspas em JSON passado a .exe)
$body = Join-Path $env:TEMP 'dio-cost-query.json'
Write-Utf8NoBom $body '{"type":"ActualCost","timeframe":"MonthToDate","dataset":{"granularity":"None","aggregation":{"totalCost":{"name":"Cost","function":"Sum"}}}}'
$currency = & az rest --method post --url "https://management.azure.com/subscriptions/$SubId/providers/Microsoft.CostManagement/query?api-version=2025-03-01" --body "@$body" --query 'properties.rows[0][1]' -o tsv 2>$null
if ($currency) { Write-Ok "Moeda de cobrança: $currency" } else { Write-Warn2 'Sem linhas de custo no mês; moeda não retornada (normal em conta sem uso).' }

$lines = @("Assinatura: $SubName", "Estado: $SubState", "Subscription ID: $SubId", "Tenant ID: $TenantId", "Usuário: $AzUser",
           "Moeda (Cost Management): $(if ($currency) { $currency } else { 'indisponível' })", '', 'Providers:')
foreach ($p in $providers) { $lines += ('  {0,-28} {1}' -f $p, (& az provider show --namespace $p --query registrationState -o tsv)) }
$lines += '', "Extensão datafactory: $(& az extension show --name datafactory --query version -o tsv)"
Save-Evidence '01-setup.txt' ($lines -join "`n")
Write-Ok 'Setup concluído. Próximo: .\scripts\powershell\02_deploy_infra.ps1'
