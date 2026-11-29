# Checklist de prints

Os prints são capturados automaticamente (Playwright) no segundo prompt, depois da implantação real. Todos passam por máscara de GUID, e-mail, nome de diretório e área da conta antes de entrar no repositório.

| # | Arquivo | Onde | O que precisa aparecer | Status |
|---|---|---|---|---|
| 01 | `01-assinatura.png` | Assinaturas > Azure subscription 1 > Visão geral | Ativo, Plano do Azure, custo atual, serviços gratuitos de 12 meses | ✔ |
| 02 | `02-grupo-recursos-tags.png` | `rg-dio-dbx-dev-brs-001` > Visão geral (tags expandidas) | recursos e as 7 tags, incluindo `expira-em` | ✔ (refeito) |
| 03 | `03-adf-visao-geral.png` | `adf-dio-dbx-dev-brs-001` > Visão geral | nome, região, status, "Iniciar estúdio" | ✔ |
| 04 | `04-adf-studio-pipeline.png` | ADF Studio > Autor > `pl_demo_wait` | canvas com `wait_curto` → `set_status` | ✔ |
| 05 | `05-adf-execucoes.png` | ADF Studio > Monitorar > Execuções de pipeline | 3 execuções com Êxito | ✔ |
| 06 | `06-metricas.png` | Data Factory > Métricas | sucesso/falha nas últimas 24 h | ✔ |
| 07 | `07-alerta.png` | Monitor > Alertas > Regras de alerta | `alert-adf-falhas-…`, condição e `ag-dio-dbx-dev-glb-001` | ✔ |
| 08 | `08-budget.png` | Gerenciamento de Custos > Orçamentos | `budget-dio-dbx-sub-glb-000` (R$ 25) e `budget-dio-dbx-dev-brs-001` (R$ 10) | ✔ |
| 09 | `09-analise-custos.png` | Análise de custo, escopo do grupo | gráfico (zerado é esperado no mesmo dia; explicar na legenda) | ✔ ("Não é possível carregar", explicado) |
| 10 | `10-dashboard.png` | Painel "DIO Databricks 01 - ADF e custos" | tiles de markdown, métricas e lista de recursos | ✔ |
| 11 | `11-arm-template.png` | Grupo > Implantações (e Exportar modelo) | implantações com sucesso | ✔ |
| 12 | `12-cloud-shell.png` | shell.azure.com > Bash, sem storage | `git clone`, `01_setup.sh`, `az resource list` | ✔ (refeito; lista via REST do grupo) |
| 13 | `13-limpeza.png` | Grupos de recursos, após o `99_cleanup` | grupo do desafio ausente; budget da assinatura mantido | ✔ (budget confirmado em `evidencias/99-limpeza.txt`) |

Regra de custo para os prints: no máximo 2 execuções extras do pipeline (`03_run_pipeline 2`) e nunca criar Storage Account, inclusive a oferecida pelo Cloud Shell. Se o Cloud Shell exigir storage, o print 12 vira `12-cli-local.png` com a saída real da CLI local, com legenda dizendo isso.
