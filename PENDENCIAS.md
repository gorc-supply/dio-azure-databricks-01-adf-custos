# Pendências e status

Atualizado em 29/11/2026.

## Status por fase

| Fase | Entrega | Status | Observação |
|---|---|---|---|
| 0 | Diagnóstico | **Parcial** | `git` e `gh` OK. **Azure CLI não instalado**: assinatura, moeda e providers não puderam ser conferidos por CLI. Plano em [ADR-000](docs/decisions/ADR-000-plano.md). |
| 1 | Fundação | Concluída | repo, `.gitignore` (inclui `PROMPT.md` e `PROMPT-PRINTS.md`), `.env.example`, pastas, [nomenclatura](docs/nomenclatura.md) |
| 2 | IaC | **Parcial** | 4 templates + exemplos, aprovados na validação offline ([evidência](evidencias/validacao-offline.txt)). `validate` e `what-if` reais rodam dentro dos scripts 02 e 04. |
| 3 | Scripts | Concluída | Bash e PowerShell 01–05 e 99, ensaiados ponta a ponta com um `az` simulado |
| 4 | Execução | **Bloqueada** | depende do Azure CLI + `az login` (itens 1 a 3 abaixo) |
| 5 | Export e custos | **Parcial** | [custos.md](docs/custos.md) com preços oficiais e estimativa; export e comparação final dependem da fase 4 |
| 6 | Documentação | Concluída | README com espaço para os 13 prints, checklist, referências, passo a passo do portal |
| 7 | Publicação | Concluída | repo público, commits semânticos publicados, `check-secrets.sh` aprovado antes de cada push |
| 8 | Divulgação | Concluída (rascunho) | [post](docs/portfolio/linkedin-post.md) e [card](docs/portfolio/card-site.md), para publicar depois dos prints |
| 9 | Relatório | Concluída | este arquivo |

## Recursos existindo agora no Azure

Nenhum recurso foi criado nesta etapa. Custo até agora: R$ 0,00.

Depois que você rodar os passos 01 a 05, vão existir:

| Nome | Tipo | Custo esperado por dia |
|---|---|---|
| `rg-dio-dbx-dev-brs-001` | Grupo de recursos | R$ 0,00 |
| `adf-dio-dbx-dev-brs-001` (+ `pl_demo_wait`) | Data Factory | R$ 0,00 parado; ≈ R$ 0,011 por execução do pipeline |
| `ag-dio-dbx-dev-glb-001` | Action Group | R$ 0,00 (1.000 e-mails/mês grátis) |
| `alert-adf-falhas-dio-dbx-dev-brs-001` | Alerta de métrica | R$ 0,00 (10 séries/mês grátis) |
| `dash-dio-dbx-dev-brs-001` | Dashboard | R$ 0,00 |
| `budget-dio-dbx-dev-brs-001` | Budget do grupo (R$ 10) | R$ 0,00 |
| `budget-dio-dbx-sub-glb-000` | Budget da assinatura (R$ 25, **permanente**) | R$ 0,00 |

O prompt de prints (`PROMPT-PRINTS.md`) faz a limpeza no fim, apagando só o grupo. Rode-o **no mesmo dia** da implantação.

## Pendências que dependem de você (em ordem)

| # | O quê | Comando | Tempo |
|---|---|---|---|
| 1 | Instalar o Azure CLI (pede UAC) e **reabrir o terminal/VS Code** | `winget install --exact --id Microsoft.AzureCLI` | 5 min |
| 2 | Logar com a conta pessoal (Outlook, **não** a da UPE) e conferir | `az login` → `az account set --subscription "Azure subscription 1"` → `az account show --query "{nome:name, estado:state}" -o table` | 2 min |
| 3 | Rodar a implantação real (no Git Bash, na pasta do projeto). Ou peça para mim: "rode os scripts 01 a 05". | `bash scripts/cloudshell/01_setup.sh && bash scripts/cloudshell/02_deploy_infra.sh && bash scripts/cloudshell/03_run_pipeline.sh 3 && bash scripts/cloudshell/04_monitoring.sh && bash scripts/cloudshell/05_cost_report.sh` | 15 min |
| 4 | Conferir e publicar as evidências | `bash scripts/check-secrets.sh` → `git add evidencias infra/exported` → `git commit -m "docs(evidence): add sanitized outputs from real deployment"` → `git push` | 3 min |
| 5 | Prints + limpeza, **no mesmo dia** | no Claude Code: "leia o PROMPT-PRINTS.md e execute tudo" | 30 min |
| 6 | No dia seguinte: custo real (o Cost Management atrasa) e fechar a comparação exportado × autoral | `bash scripts/cloudshell/05_cost_report.sh` antes da limpeza, ou ver a Análise de custos no portal depois; atualizar a seção "Consumo real" do README e os ☐ de [arm-exportado-vs-autoral.md](docs/arm-exportado-vs-autoral.md) | 10 min |
| 7 | Conferir se o Data Factory está na sua lista de serviços gratuitos | Portal > Assinaturas > Azure subscription 1 > Serviços gratuitos | 2 min |
| 8 | Remover o aviso de "Status" do topo do README e publicar o post/card | editar `README.md`; usar `docs/portfolio/` | 10 min |
| 9 | Entregar na DIO | botão "entregar projeto" com o link abaixo | 1 min |

Observação sobre o item 6: o grupo é apagado no item 5, então o custo do grupo some da visão por grupo, mas continua visível na Análise de custos da **assinatura** (filtrando por `desafio = 01` ou pelo nome do grupo).

## Decisões que tomei sozinho

Todas registradas em [docs/decisions/](docs/decisions/):

- [ADR-000](docs/decisions/ADR-000-plano.md) — seguir offline sem instalar o Azure CLI por conta própria
- [ADR-001](docs/decisions/ADR-001-regiao.md) — Brazil South, código `brs`; `glb` para recursos globais
- [ADR-002](docs/decisions/ADR-002-decisoes-tecnicas.md) — nome do repo, dashboard dentro do `monitoring.json`, apiVersions, idempotência da data dos budgets, budget do grupo notificando o Action Group, alerta sem dimensão, **e-mail noreply do GitHub nos commits** (o e-mail global do Git é um Gmail pessoal), nome do ADF

## Repositório

https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos
