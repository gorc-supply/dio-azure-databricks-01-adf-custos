# Pendências e status

Atualizado em 29/11/2026.

## Status por fase

| Fase | Entrega | Status | Observação |
| --- | --- | --- | --- |
| 0 | Diagnóstico | Concluída | Azure CLI 2.93 logado na `Azure subscription 1` (Enabled); providers registrados; moeda **BRL**; oferta `FreeTrial_2014-09-01` com limite de gastos `On` ([ADR-003](docs/decisions/ADR-003-tipo-de-assinatura.md)) |
| 1 | Fundação | Concluída | repo, `.gitignore` (inclui `PROMPT.md` e `PROMPT-PRINTS.md`), `.env.example`, pastas, [nomenclatura](docs/nomenclatura.md) |
| 2 | IaC | Concluída | validação offline + `validate` e `what-if` reais antes de cada deploy |
| 3 | Scripts | Concluída | Bash e PowerShell 01–05 e 99, corrigidos durante a execução real |
| 4 | Execução | Concluída | deploy real, **3 execuções Succeeded**; nenhuma execução extra no prompt de prints |
| 5 | Export e custos | **Parcial** | export e [comparação](docs/arm-exportado-vs-autoral.md) fechados; custo medido ainda não publicado pelo Cost Management |
| 6 | Documentação | Concluída | README com os 13 prints e legendas do que cada um mostra |
| 7 | Publicação | Concluída | repo público, `check-secrets.sh` aprovado antes de cada push |
| 8 | Divulgação | Concluída (rascunho) | [post](docs/portfolio/linkedin-post.md) e [card](docs/portfolio/card-site.md) |
| 9 | Relatório | Concluída | este arquivo |
| Prints | 13 prints | Concluída | [verificação](images/VERIFICACAO.md): checagem visual + OCR; 1 falso positivo documentado |
| Limpeza | `99_cleanup` | Concluída | `az group exists` = `false` às 15h30 (UTC) de 29/11/2026 ([evidência](evidencias/99-limpeza.txt)) |

## Recursos existindo agora no Azure

| Nome | Tipo | Gera custo? |
| --- | --- | --- |
| `budget-dio-dbx-sub-glb-000` | Budget da assinatura (R$ 25/mês, **permanente**) | Não. Budget não é cobrado |

O grupo `rg-dio-dbx-dev-brs-001` foi apagado junto com o Data Factory, o pipeline, o alerta, o Action Group, o dashboard e o budget do grupo. A assinatura continua em avaliação gratuita (`FreeTrial_2014-09-01`, limite de gastos `On`); nenhum upgrade foi feito.

## Pendências que dependem de você (em ordem)

| # | O quê | Como | Tempo |
| --- | --- | --- | --- |
| 1 | Conferir o README no GitHub (imagens e legendas) | abrir o link abaixo | 5 min |
| 2 | Amanhã: anotar o custo real | Portal > Gerenciamento de Custos > Análise de custo, escopo da **assinatura**, filtro por tag `desafio = 01`; atualizar "Consumo real" no README e em `docs/custos.md` | 10 min |
| 3 | Remover o aviso de "Status" do topo do README e publicar o post/card | editar `README.md`; usar `docs/portfolio/` | 10 min |
| 4 | Entregar na DIO | botão "entregar projeto" com o link abaixo | 1 min |
| 5 | (opcional) Conferir se o Data Factory está na lista de serviços gratuitos | Portal > Assinaturas > Azure subscription 1 > Serviços gratuitos | 2 min |

## Decisões que tomei sozinho

Todas registradas em [docs/decisions/](docs/decisions/):

- [ADR-000](docs/decisions/ADR-000-plano.md) — seguir offline sem instalar o Azure CLI por conta própria (superado: o CLI foi instalado e a execução real foi feita)
- [ADR-001](docs/decisions/ADR-001-regiao.md) — Brazil South, código `brs`; `glb` para recursos globais
- [ADR-002](docs/decisions/ADR-002-decisoes-tecnicas.md) — nome do repo, dashboard dentro do `monitoring.json`, apiVersions, idempotência da data dos budgets, budget do grupo notificando o Action Group, alerta sem dimensão, **e-mail noreply do GitHub nos commits** (o e-mail global do Git é um Gmail pessoal), nome do ADF
- [ADR-003](docs/decisions/ADR-003-tipo-de-assinatura.md) — correção: a assinatura é avaliação gratuita (crédito e limite de gastos), não Pay-As-You-Go; budgets e limpeza mantidos como boa prática; nunca clicar em "Atualizar"

## Repositório

https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos
