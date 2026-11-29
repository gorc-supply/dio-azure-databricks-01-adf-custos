# 04_monitoring: Action Group, alerta de métrica, budget do grupo (R$ 10) e dashboard (monitoring.json)
# + budget PERMANENTE da assinatura (R$ 25, budget-subscription.json). E-mail só nos *.local.json.
# Uso: .\scripts\powershell\04_monitoring.ps1
. "$PSScriptRoot\_common.ps1"
Assert-Subscription
& az group show -n $RgName --query name -o tsv 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { Stop-WithError "Grupo $RgName não existe. Rode o 02 antes." }

$email = Get-AlertEmail
Write-Ok 'E-mail de alerta lido da conta logada (não será exibido nem versionado)'

$rgScope  = "/subscriptions/$SubId/resourceGroups/$RgName"
$subScope = "/subscriptions/$SubId"
$rgStart  = Get-BudgetStartDate $rgScope $BudgetRgName
$subStart = Get-BudgetStartDate $subScope $BudgetSubName
Write-Info "startDate dos budgets: grupo=$rgStart | assinatura=$subStart"
$env:AZURE_CORE_NO_COLOR = 'true'

# ------------------------------------------------------------------ grupo
$monParams = Join-Path $ArmDir 'monitoring.parameters.local.json'
Write-ParamsFile $monParams @{
  factoryName = $AdfName; alertEmail = $email; actionGroupName = $AgName; actionGroupShortName = $AgShort
  alertName = $AlertName; dashboardName = $DashName; budgetName = $BudgetRgName; budgetAmount = $BudgetRgValor
  budgetStartDate = $rgStart; tags = (Get-TagsObject 'arm-template')
}
$monTpl = Join-Path $ArmDir 'monitoring.json'
Invoke-Az deployment group validate -g $RgName --template-file $monTpl --parameters "@$monParams" --query 'properties.provisioningState' -o tsv | Out-Null
$wi = Invoke-Az deployment group what-if -g $RgName --template-file $monTpl --parameters "@$monParams"
$wi | Write-Host; Save-Evidence '04-what-if-monitoring.txt' $wi
$dep = Invoke-Az deployment group create -g $RgName --name ('monitoring-' + (Get-Date).ToUniversalTime().ToString('yyyyMMddHHmmss')) --template-file $monTpl --parameters "@$monParams" --query '{deployment:name, state:properties.provisioningState, outputs:properties.outputs}' -o json
Save-Evidence '04-deploy-monitoring.json' $dep

# ------------------------------------------------------------------ assinatura
$subParams = Join-Path $ArmDir 'budget-subscription.parameters.local.json'
Write-ParamsFile $subParams @{ budgetName = $BudgetSubName; amount = $BudgetSubValor; startDate = $subStart; contactEmails = @($email); locale = 'pt-br' }
$subTpl = Join-Path $ArmDir 'budget-subscription.json'
Invoke-Az deployment sub validate --location $Location --template-file $subTpl --parameters "@$subParams" --query 'properties.provisioningState' -o tsv | Out-Null
$wi2 = Invoke-Az deployment sub what-if --location $Location --template-file $subTpl --parameters "@$subParams"
$wi2 | Write-Host; Save-Evidence '04-what-if-budget-sub.txt' $wi2
$dep2 = Invoke-Az deployment sub create --location $Location --name ('budget-sub-' + (Get-Date).ToUniversalTime().ToString('yyyyMMddHHmmss')) --template-file $subTpl --parameters "@$subParams" --query '{deployment:name, state:properties.provisioningState}' -o json
Save-Evidence '04-deploy-budget-sub.json' $dep2

# ------------------------------------------------------------------ conferência
$out = @('== Recursos no grupo ==', (Invoke-Az resource list -g $RgName --query '[].{nome:name, tipo:type, local:location}' -o table | Out-String), '== Alerta ==')
$out += (Invoke-Az monitor metrics alert show -g $RgName -n $AlertName --query '{nome:name, ativo:enabled, severidade:severity, janela:windowSize, criterio:criteria.allOf[0].metricName, operador:criteria.allOf[0].operator, limite:criteria.allOf[0].threshold}' -o json | Out-String)
$out += '== Budgets =='
foreach ($pair in @(@($rgScope, $BudgetRgName), @($subScope, $BudgetSubName))) {
  $b = & az rest --method get --url "https://management.azure.com$($pair[0])/providers/Microsoft.Consumption/budgets/$($pair[1])?api-version=2024-08-01" --query '{nome:name, valor:properties.amount, periodo:properties.timeGrain, inicio:properties.timePeriod.startDate, gastoAtual:properties.currentSpend, limites:properties.notifications.*.threshold}' -o json 2>$null
  $out += $(if ($LASTEXITCODE -eq 0) { $b | Out-String } else { "  $($pair[1]): não encontrado (pode levar alguns minutos)" })
}
$out | Write-Host
Save-Evidence '04-monitoramento.txt' ($out -join "`n")
Write-Ok 'Monitoramento pronto. Próximo: .\scripts\powershell\05_cost_report.ps1'
