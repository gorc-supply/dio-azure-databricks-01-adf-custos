# Funções e configuração compartilhadas pelos scripts .ps1 (equivalentes aos de scripts/cloudshell).
# Compatível com Windows PowerShell 5.1 e PowerShell 7. Não execute direto: use dot-source (. "$PSScriptRoot\_common.ps1").
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$ArmDir   = Join-Path $RepoRoot 'infra\arm'
$EvidDir  = Join-Path $RepoRoot 'evidencias'
New-Item -ItemType Directory -Force -Path $EvidDir | Out-Null

# ---------------------------------------------------------------- .env opcional (ignorado pelo Git)
$envFile = Join-Path $RepoRoot '.env'
if (Test-Path $envFile) {
  Get-Content $envFile | Where-Object { $_ -match '^\s*([A-Z_]+)\s*=\s*"?([^"]*)"?\s*$' } | ForEach-Object {
    [Environment]::SetEnvironmentVariable($Matches[1], $Matches[2], 'Process')
  }
}
function Get-Cfg([string]$Name, [string]$Default) {
  $v = [Environment]::GetEnvironmentVariable($Name, 'Process')
  if ([string]::IsNullOrWhiteSpace($v)) { return $Default } else { return $v }
}

$ExpectedSubscription = Get-Cfg 'EXPECTED_SUBSCRIPTION' 'Azure subscription 1'
$Projeto       = Get-Cfg 'PROJETO' 'dio-dbx'
$Ambiente      = Get-Cfg 'AMBIENTE' 'dev'
$Location      = Get-Cfg 'LOCATION' 'brazilsouth'
$RegiaoCodigo  = Get-Cfg 'REGIAO_CODIGO' 'brs'
$Seq           = Get-Cfg 'SEQ' '001'
$TagProjeto    = Get-Cfg 'TAG_PROJETO' 'dio-azure-databricks'
$TagDono       = Get-Cfg 'TAG_DONO' 'gorc-supply'
$TagCentroCusto= Get-Cfg 'TAG_CENTRO_CUSTO' 'cc-estudos-dados'
$TagDesafio    = Get-Cfg 'TAG_DESAFIO' '01'
$TagExpiraEm   = Get-Cfg 'TAG_EXPIRA_EM' (Get-Date -Format 'yyyy-MM-dd')
$BudgetRgValor = [int](Get-Cfg 'BUDGET_RG_VALOR' '10')
$BudgetSubValor= [int](Get-Cfg 'BUDGET_SUB_VALOR' '25')

# ---------------------------------------------------------------- nomes (docs/nomenclatura.md)
$Sufixo       = "$Projeto-$Ambiente-$RegiaoCodigo-$Seq"
$RgName       = "rg-$Sufixo"
$AdfName      = "adf-$Sufixo"
$PipelineName = 'pl_demo_wait'
$AgName       = "ag-$Projeto-$Ambiente-glb-$Seq"
$AgShort      = 'ag-diodbx'
$AlertName    = "alert-adf-falhas-$Sufixo"
$DashName     = "dash-$Sufixo"
$BudgetRgName = "budget-$Sufixo"
$BudgetSubName= "budget-$Projeto-sub-glb-000"

# ---------------------------------------------------------------- saída
function Write-Info($m) { Write-Host "[info] $m" -ForegroundColor Cyan }
function Write-Ok($m)   { Write-Host "[ ok ] $m" -ForegroundColor Green }
function Write-Warn2($m){ Write-Host "[aviso] $m" -ForegroundColor Yellow }
function Stop-WithError($m) { Write-Host "[erro] $m" -ForegroundColor Red; exit 1 }

# Executa o az e falha se o exit code for diferente de zero
function Invoke-Az {
  $out = & az @args
  if ($LASTEXITCODE -ne 0) { Stop-WithError "Falhou: az $($args -join ' ')" }
  return $out
}

# ---------------------------------------------------------------- trava de assinatura
function Assert-Subscription {
  if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
    Stop-WithError 'Azure CLI (az) não encontrado. Instale com: winget install --exact --id Microsoft.AzureCLI'
  }
  $raw = & az account show -o json 2>$null
  if ($LASTEXITCODE -ne 0 -or -not $raw) { Stop-WithError 'az não está logado. Rode: az login' }
  $acc = ($raw | Out-String) | ConvertFrom-Json
  $script:SubName = $acc.name; $script:SubState = $acc.state; $script:SubId = $acc.id
  $script:TenantId = $acc.tenantId; $script:AzUser = $acc.user.name
  if ($SubName -ne $ExpectedSubscription) {
    Stop-WithError "Assinatura ativa é '$SubName', esperado '$ExpectedSubscription'. Use: az account set --subscription `"$ExpectedSubscription`""
  }
  if ($SubState -ne 'Enabled') { Stop-WithError "Assinatura '$SubName' está '$SubState' (esperado Enabled)." }
  Write-Ok "Assinatura conferida: '$SubName' (Enabled)"
}

# ---------------------------------------------------------------- sanitização
function ConvertTo-Sanitized([string]$Text) {
  if ($script:SubId)    { $Text = $Text -replace [regex]::Escape($script:SubId), '<subscription-id>' }
  if ($script:TenantId) { $Text = $Text -replace [regex]::Escape($script:TenantId), '<tenant-id>' }
  if ($script:AzUser)   { $Text = $Text -replace [regex]::Escape($script:AzUser), '<email>' }
  $Text = $Text -replace '[A-Za-z0-9-]+\.onmicrosoft\.com', '<tenant>.onmicrosoft.com'
  $Text = $Text -replace '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}', '<email>'
  $Text = $Text -replace '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}', '<guid>'
  return $Text
}
function Write-Utf8NoBom([string]$Path, [string]$Content) {
  [IO.File]::WriteAllText($Path, $Content, (New-Object Text.UTF8Encoding($false)))
}
function Save-Evidence([string]$FileName, $Content) {
  $text = ($Content | Out-String)
  $hdr = "# $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')) | gerado por $(Split-Path -Leaf $MyInvocation.PSCommandPath) | saída sanitizada`n"
  Write-Utf8NoBom (Join-Path $EvidDir $FileName) ($hdr + (ConvertTo-Sanitized $text))
  Write-Ok "Evidência salva: evidencias/$FileName"
}

# ---------------------------------------------------------------- tags
function Get-TagsCli([string]$CriadoVia) {
  @("projeto=$TagProjeto", "ambiente=$Ambiente", "dono=$TagDono", "centro-de-custo=$TagCentroCusto",
    "desafio=$TagDesafio", "criado-via=$CriadoVia", "expira-em=$TagExpiraEm")
}
function Get-TagsObject([string]$CriadoVia) {
  [ordered]@{ 'projeto' = $TagProjeto; 'ambiente' = $Ambiente; 'dono' = $TagDono; 'centro-de-custo' = $TagCentroCusto
              'desafio' = $TagDesafio; 'criado-via' = $CriadoVia; 'expira-em' = $TagExpiraEm }
}

# Grava um arquivo de parâmetros ARM (*.parameters.local.json, ignorado pelo Git)
function Write-ParamsFile([string]$Path, [hashtable]$Values) {
  $p = [ordered]@{}
  foreach ($k in $Values.Keys) { $p[$k] = @{ value = $Values[$k] } }
  $doc = [ordered]@{
    '$schema' = 'https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#'
    contentVersion = '1.0.0.0'
    parameters = $p
  }
  Write-Utf8NoBom $Path ($doc | ConvertTo-Json -Depth 10)
}

# ---------------------------------------------------------------- e-mail e budgets
function Get-AlertEmail {
  $e = Get-Cfg 'ALERT_EMAIL' ''
  if (-not $e) { $e = (& az account show --query user.name -o tsv) }
  if ($e -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { Stop-WithError 'Não consegui ler um e-mail válido da conta logada. Defina ALERT_EMAIL no .env.' }
  return $e
}
function Get-BudgetStartDate([string]$Scope, [string]$Name) {
  $d = & az rest --method get --url "https://management.azure.com$Scope/providers/Microsoft.Consumption/budgets/$($Name)?api-version=2024-08-01" --query 'properties.timePeriod.startDate' -o tsv 2>$null
  if ($LASTEXITCODE -eq 0 -and $d) { return ($d -split 'T')[0] }
  $global:LASTEXITCODE = 0
  return (Get-Date -Format 'yyyy-MM-01')
}

# Lista os recursos do grupo pelo endpoint do próprio grupo. O `az resource list` usa o endpoint
# da assinatura com $filter, que demora a enxergar recursos recém-criados (volta vazio por um tempo).
function Get-RgResourcesTable([string]$Rg) {
  Invoke-Az rest --method get --url "https://management.azure.com/subscriptions/$($script:SubId)/resourceGroups/$Rg/resources?api-version=2021-04-01" --query 'value[].{nome:name, tipo:type, local:location}' -o table
}
