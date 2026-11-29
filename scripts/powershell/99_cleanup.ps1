# 99_cleanup: apaga APENAS o grupo de recursos do desafio. O budget da assinatura (R$ 25) FICA.
# NÃO rode antes de tirar os prints. Pede confirmação digitando o nome do grupo (ou use -Yes).
# Uso: .\scripts\powershell\99_cleanup.ps1 [-Yes]
param([switch]$Yes)
. "$PSScriptRoot\_common.ps1"
Assert-Subscription

if ((& az group exists -n $RgName) -ne 'true') { Write-Ok "Grupo $RgName já não existe. Nada a fazer."; exit 0 }

Write-Info "Recursos que serão apagados junto com ${RgName}:"
Invoke-Az resource list -g $RgName --query '[].{nome:name, tipo:type}' -o table | Write-Host

if (-not $Yes) {
  $answer = Read-Host "Digite o nome do grupo para confirmar ($RgName)"
  if ($answer -ne $RgName) { Stop-WithError 'Confirmação não confere. Nada foi apagado.' }
}

Write-Info "Apagando $RgName (aguardando terminar)..."
Invoke-Az group delete --name $RgName --yes | Out-Null
$exists = & az group exists -n $RgName
if ($exists -ne 'false') { Stop-WithError "az group exists ainda retorna '$exists'." }

$out = @("az group exists -n $RgName -> $exists", '', 'Grupos de recursos restantes na assinatura:',
         (Invoke-Az group list --query '[].{nome:name, local:location}' -o table | Out-String),
         'Budget permanente da assinatura (deve continuar existindo):')
$b = & az rest --method get --url "https://management.azure.com/subscriptions/$SubId/providers/Microsoft.Consumption/budgets/$($BudgetSubName)?api-version=2024-08-01" --query '{nome:name, valor:properties.amount, periodo:properties.timeGrain}' -o json 2>$null
$out += $(if ($LASTEXITCODE -eq 0) { $b | Out-String } else { "  ($BudgetSubName não encontrado)" })
$out | Write-Host
Save-Evidence '99-limpeza.txt' ($out -join "`n")
Write-Ok 'Limpeza concluída. O budget da assinatura continua como alarme da série.'
