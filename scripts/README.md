# Scripts do Desafio 1

Dois conjuntos com o mesmo comportamento:

- `cloudshell/` — Bash, feitos para o **Azure Cloud Shell** (é o que o desafio pede). Também rodam em Git Bash/WSL com o Azure CLI instalado.
- `powershell/` — equivalentes `.ps1` para rodar local no Windows (PowerShell 5.1 ou 7).

Todos começam conferindo se a assinatura ativa é `Azure subscription 1` e se está `Enabled`. Se não for, abortam sem criar nada.

## Ordem

| # | Script | O que faz | Custo |
|---|---|---|---|
| 01 | `01_setup` | confere assinatura, registra providers, instala a extensão `datafactory`, mostra a moeda | zero |
| 02 | `02_deploy_infra` | cria `rg-dio-dbx-dev-brs-001` com tags e implanta o ADF + `pl_demo_wait` (validate → what-if → create) | zero parado |
| 03 | `03_run_pipeline [N]` | dispara o pipeline N vezes (padrão 3, máximo 5) e espera terminar | ≈ R$ 0,011 por execução |
| 04 | `04_monitoring` | Action Group, alerta de falha, budget do grupo (R$ 10), dashboard e budget da assinatura (R$ 25, permanente) | zero (dentro das cotas gratuitas) |
| 05 | `05_cost_report` | custo do mês por serviço (grupo e assinatura), budgets e `az group export` | zero |
| 99 | `99_cleanup` | apaga **só** o grupo e confirma com `az group exists` | — |

As saídas vão para `evidencias/` já sanitizadas (IDs viram `<subscription-id>`, `<guid>`, e-mail vira `<email>`). O e-mail de alerta é lido da conta logada e só existe nos arquivos `infra/arm/*.parameters.local.json`, que o `.gitignore` bloqueia.

## No Cloud Shell

1. Abra [shell.azure.com](https://shell.azure.com) e escolha **Bash**.
2. Na tela de armazenamento, escolha **"Não é necessária uma conta de armazenamento"** (sessão efêmera). Não crie Storage Account: isso gera custo fora do escopo do desafio.
3. Rode:

```bash
git clone https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos.git
cd dio-azure-databricks-01-adf-custos
az account show --query "{assinatura:name, estado:state}" -o table
bash scripts/cloudshell/01_setup.sh
bash scripts/cloudshell/02_deploy_infra.sh
bash scripts/cloudshell/03_run_pipeline.sh 3
bash scripts/cloudshell/04_monitoring.sh
bash scripts/cloudshell/05_cost_report.sh
```

Como a sessão é efêmera, as evidências geradas somem quando o Cloud Shell fecha. Para trazê-las ao repositório, use o botão **Gerenciar arquivos > Baixar** ou rode os mesmos scripts localmente (abaixo).

## Local no Windows (PowerShell)

```powershell
winget install --exact --id Microsoft.AzureCLI   # uma vez; reabra o terminal
az login                                          # conta pessoal (Outlook), não a da UPE
az account set --subscription "Azure subscription 1"
.\scripts\powershell\01_setup.ps1
.\scripts\powershell\02_deploy_infra.ps1
.\scripts\powershell\03_run_pipeline.ps1 -N 3
.\scripts\powershell\04_monitoring.ps1
.\scripts\powershell\05_cost_report.ps1
```

Se a política de execução bloquear: `Set-ExecutionPolicy -Scope Process Bypass`.

## Limpeza

Só depois dos prints:

```bash
bash scripts/cloudshell/99_cleanup.sh          # pede para digitar o nome do grupo
```

```powershell
.\scripts\powershell\99_cleanup.ps1
```

O budget da assinatura (`budget-dio-dbx-sub-glb-000`, R$ 25) continua existindo de propósito.

## Utilitários

- `node scripts/validate-arm-offline.js` — checagem offline dos templates (JSON, parâmetros, apiVersions, regras de nome).
- `bash scripts/check-secrets.sh` — procura GUID, e-mail, tenant e token no conteúdo staged e rastreado. Rode antes de cada push.

## Configuração opcional

Copie `.env.example` para `.env` para trocar região, sequencial, valores de budget, data `expira-em` etc. Sem `.env`, os padrões da série valem.
