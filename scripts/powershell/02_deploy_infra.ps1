# 02_deploy_infra: cria o grupo com tags e implanta o ADF + pipeline (validate + what-if antes). Idempotente.
# Uso: .\scripts\powershell\02_deploy_infra.ps1
. "$PSScriptRoot\_common.ps1"
Assert-Subscription

Write-Info "Grupo de recursos: $RgName ($Location) | expira-em=$TagExpiraEm"
$rg = Invoke-Az group create --name $RgName --location $Location --tags (Get-TagsCli 'azure-cli') --query '{name:name, location:location, state:properties.provisioningState, tags:tags}' -o json
Save-Evidence '02-grupo-recursos.json' $rg

$params = Join-Path $ArmDir 'azuredeploy.parameters.local.json'
Write-ParamsFile $params @{ factoryName = $AdfName; location = $Location; pipelineName = $PipelineName; waitSeconds = 5; tags = (Get-TagsObject 'arm-template') }
Write-Ok 'Parâmetros locais: infra/arm/azuredeploy.parameters.local.json'

$tpl = Join-Path $ArmDir 'azuredeploy.json'
Invoke-Az deployment group validate -g $RgName --template-file $tpl --parameters "@$params" --query 'properties.provisioningState' -o tsv | Out-Null
Write-Ok 'validate: OK'

$env:AZURE_CORE_NO_COLOR = 'true'
$whatIf = Invoke-Az deployment group what-if -g $RgName --template-file $tpl --parameters "@$params"
$whatIf | Write-Host
Save-Evidence '02-what-if.txt' $whatIf

$deployName = 'adf-' + (Get-Date).ToUniversalTime().ToString('yyyyMMddHHmmss')
Write-Info "Implantando ($deployName)..."
$dep = Invoke-Az deployment group create -g $RgName --name $deployName --template-file $tpl --parameters "@$params" --query '{deployment:name, state:properties.provisioningState, duration:properties.duration, outputs:properties.outputs}' -o json
Save-Evidence '02-deploy-adf.json' $dep

Save-Evidence '02-adf.json' (Invoke-Az datafactory show -g $RgName -n $AdfName --query '{name:name, location:location, state:provisioningState, identity:identity.type, tags:tags}' -o json)
Save-Evidence '02-pipeline.json' (Invoke-Az datafactory pipeline show -g $RgName --factory-name $AdfName -n $PipelineName --query '{name:name, activities:activities[].{name:name, type:type}}' -o json)
Write-Ok 'Infra implantada. Próximo: .\scripts\powershell\03_run_pipeline.ps1 -N 3'
