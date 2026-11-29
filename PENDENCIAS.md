# Pendências e status

Atualizado em 29/11/2026.

## Status por fase

| Fase | Entrega | Status | Observação |
| --- | --- | --- | --- |
| 0 | Diagnóstico | Concluída | Azure CLI 2.93 logado na `Azure subscription 1` (Enabled); providers registrados; moeda **BRL** confirmada pelos budgets |
| 1 | Fundação | Concluída | repo, `.gitignore` (inclui `PROMPT.md` e `PROMPT-PRINTS.md`), `.env.example`, pastas, [nomenclatura](docs/nomenclatura.md) |
| 2 | IaC | Concluída | validação offline + `validate` e `what-if` reais antes de cada deploy ([02](evidencias/02-what-if.txt), [04](evidencias/04-what-if-monitoring.txt)) |
| 3 | Scripts | Concluída | Bash e PowerShell 01–05 e 99; três correções feitas durante a execução real (UTF-8 das evidências no Windows, listagem de recursos, formato das tabelas) |
| 4 | Execução | Concluída | deploy real, **3 execuções Succeeded**, alerta, Action Group, dashboard e 2 budgets; evidências sanitizadas em [evidencias/](evidencias/) |
| 5 | Export e custos | **Parcial** | export feito e [comparação fechada](docs/arm-exportado-vs-autoral.md); custo medido ainda não publicado pelo Cost Management (normal no mesmo dia) |
| 6 | Documentação | Concluída | README atualizado com a execução real; os 13 prints ficam para o prompt de prints |
| 7 | Publicação | Concluída | repo público, `check-secrets.sh` aprovado antes de cada push |
| 8 | Divulgação | Concluída (rascunho) | [post](docs/portfolio/linkedin-post.md) e [card](docs/portfolio/card-site.md), para publicar depois dos prints |
| 9 | Relatório | Concluída | este arquivo |

## Recursos existindo agora no Azure

Implantados em 29/11/2026 entre 14h08 e 14h13 (UTC). Execuções do pipeline usadas: **3 de 3** neste prompt (o prompt de prints ainda pode usar 2).

| Nome | Tipo | Custo esperado por dia |
| --- | --- | --- |
| `rg-dio-dbx-dev-brs-001` | Grupo de recursos | R$ 0,00 |
| `adf-dio-dbx-dev-brs-001` (+ `pl_demo_wait`) | Data Factory | R$ 0,00 parado; ≈ R$ 0,011 por execução do pipeline |
| `ag-dio-dbx-dev-glb-001` | Action Group | R$ 0,00 (1.000 e-mails/mês grátis) |
| `alert-adf-falhas-dio-dbx-dev-brs-001` | Alerta de métrica | R$ 0,00 (10 séries/mês grátis) |
| `dash-dio-dbx-dev-brs-001` | Dashboard | R$ 0,00 |
| `budget-dio-dbx-dev-brs-001` | Budget do grupo (R$ 10) | R$ 0,00 |
| `budget-dio-dbx-sub-glb-000` | Budget da assinatura (R$ 25, **permanente**) | R$ 0,00 |

Custo estimado das 3 execuções: ≈ R$ 0,03 ([custos.md](docs/custos.md)). O prompt de prints (`PROMPT-PRINTS.md`) faz a limpeza no fim, apagando só o grupo. Rode-o **hoje**.

## Pendências que dependem de você (em ordem)

| # | O quê | Comando | Tempo |
| --- | --- | --- | --- |
| 1 | Prints + limpeza, **hoje** | no Claude Code: "leia o PROMPT-PRINTS.md e execute tudo" | 30 min |
| 2 | Amanhã: anotar o custo real | Portal > Gerenciamento de Custos > Análise de custo, escopo da **assinatura**, filtro por tag `desafio = 01`; atualizar "Consumo real" no README e em `docs/custos.md` | 10 min |
| 3 | Conferir se o Data Factory está na sua lista de serviços gratuitos | Portal > Assinaturas > Azure subscription 1 > Serviços gratuitos | 2 min |
| 4 | Remover o aviso de "Status" do topo do README e publicar o post/card | editar `README.md`; usar `docs/portfolio/` | 10 min |
| 5 | Entregar na DIO | botão "entregar projeto" com o link abaixo | 1 min |

Observação sobre o item 2: o grupo é apagado no item 1, então o custo some da visão por grupo, mas continua visível na Análise de custos da **assinatura**.

## Decisões que tomei sozinho

Todas registradas em [docs/decisions/](docs/decisions/):

- [ADR-000](docs/decisions/ADR-000-plano.md) — seguir offline sem instalar o Azure CLI por conta própria (superado: o CLI foi instalado e a execução real foi feita)
- [ADR-001](docs/decisions/ADR-001-regiao.md) — Brazil South, código `brs`; `glb` para recursos globais
- [ADR-002](docs/decisions/ADR-002-decisoes-tecnicas.md) — nome do repo, dashboard dentro do `monitoring.json`, apiVersions, idempotência da data dos budgets, budget do grupo notificando o Action Group, alerta sem dimensão, **e-mail noreply do GitHub nos commits** (o e-mail global do Git é um Gmail pessoal), nome do ADF
- [ADR-003](docs/decisions/ADR-003-tipo-de-assinatura.md) — correção: a assinatura é avaliação gratuita (crédito e limite de gastos), não Pay-As-You-Go; budgets e limpeza mantidos como boa prática; nunca clicar em "Atualizar"

## Repositório

https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos
