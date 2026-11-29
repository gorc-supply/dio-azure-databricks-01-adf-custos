# 03_run_pipeline: dispara o pl_demo_wait N vezes (padrão 3, máximo 5) e espera cada execução terminar.
# Uso: .\scripts\powershell\03_run_pipeline.ps1 [-N 3]
param([ValidateRange(1, 5)][int]$N = 3)
. "$PSScriptRoot\_common.ps1"
Assert-Subscription
& az datafactory show -g $RgName -n $AdfName --query name -o tsv 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { Stop-WithError "Data Factory $AdfName não encontrado. Rode antes o 02_deploy_infra.ps1" }

$runIds = @()
for ($i = 1; $i -le $N; $i++) {
  $runId = Invoke-Az datafactory pipeline create-run -g $RgName --factory-name $AdfName --name $PipelineName --query runId -o tsv
  $runIds += $runId
  Write-Info "Execução $i/$N disparada"
  $status = 'Queued'
  for ($t = 0; $t -lt 40; $t++) {
    $status = Invoke-Az datafactory pipeline-run show -g $RgName --factory-name $AdfName --run-id $runId --query status -o tsv
    if ($status -in 'Succeeded','Failed','Cancelled') { break }
    Start-Sleep -Seconds 3
  }
  if ($status -eq 'Succeeded') { Write-Ok "Execução ${i}: $status" } else { Write-Warn2 "Execução ${i}: $status" }
}

$lines = @('{0,-6} {1,-10} {2,-22} {3,-22} {4}' -f 'run','status','inicio (UTC)','fim (UTC)','duracao_ms')
for ($k = 0; $k -lt $runIds.Count; $k++) {
  $r = (Invoke-Az datafactory pipeline-run show -g $RgName --factory-name $AdfName --run-id $runIds[$k] -o json | Out-String) | ConvertFrom-Json
  # PowerShell 7 converte datas ISO em DateTime; o 5.1 mantém string. Normaliza os dois casos.
  $fmt = { param($v) if ($v -is [datetime]) { $v.ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ss') } else { [string]$v } }
  $start = & $fmt $r.runStart; $end = & $fmt $r.runEnd
  $lines += ('{0,-6} {1,-10} {2,-22} {3,-22} {4}' -f "run-$($k+1)", $r.status, $start.Substring(0, [Math]::Min(19, $start.Length)), $end.Substring(0, [Math]::Min(19, $end.Length)), $r.durationInMs)
}
$lines += '', "Pipeline: $PipelineName | Factory: $AdfName | Grupo: $RgName", "Execuções de atividade de orquestração geradas: $($N * 2) (Wait + Set Variable por execução)"
$lines | Write-Host
Save-Evidence '03-execucoes-pipeline.txt' ($lines -join "`n")
Write-Ok 'Pronto. Próximo: .\scripts\powershell\04_monitoring.ps1'
