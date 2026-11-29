# ADR-002 — Decisões técnicas tomadas sem consulta

- **Data:** 2026-11-29
- **Status:** aceito

Cada item foi decidido pela opção recomendada, conforme o modo autônomo do prompt.

## 1. Nome do repositório

`gorc-supply/dio-azure-databricks-01-adf-custos` (a sugestão do prompt). O prefixo `dio-azure-databricks-NN-` ordena a série no GitHub.

## 2. Dashboard dentro do `monitoring.json`, com cópia em `dashboard.json`

O dashboard depende do ID do Data Factory e do grupo, igual ao alerta. Colocar tudo no `monitoring.json` deixa um único deploy de monitoramento. O `dashboard.json` existe como template isolado (mesmo conteúdo do recurso) para quem quiser recriar só o painel.

## 3. API versions (consultadas no Microsoft Learn em 2026-11-29)

| Recurso | apiVersion | Motivo |
|---|---|---|
| `Microsoft.DataFactory/factories` e `/pipelines` | `2018-06-01` | única versão GA |
| `Microsoft.Insights/actionGroups` | `2023-01-01` | GA mais recente (as posteriores são preview) |
| `Microsoft.Insights/metricAlerts` | `2018-03-01` | GA estável usada pela documentação |
| `Microsoft.Consumption/budgets` | `2024-08-01` | GA madura; a `2026-06-01` é muito recente para arriscar diferença no `what-if` |
| `Microsoft.Portal/dashboards` | `2022-12-01-preview` | é a versão usada no artigo oficial "The structure of Azure dashboards" |

## 4. Data de início dos budgets

A API exige o primeiro dia do mês. O template usa `utcNow('yyyy-MM-01')` como padrão. Para manter idempotência (o budget da assinatura é permanente e seria reimplantado nos próximos meses), os scripts leem a `startDate` do budget existente via `az rest` e a reutilizam.

## 5. Budget do grupo também notifica o Action Group

O budget do grupo manda e-mail direto **e** aciona o Action Group (`contactGroups`), o que mostra a integração budget → Azure Monitor. O budget da assinatura só usa e-mail, porque precisa sobreviver à limpeza do grupo (onde o Action Group mora).

## 6. Alerta de falha sem dimensão

`PipelineFailedRuns > 0`, agregação `Total`, janela de 5 min, avaliação a cada 5 min, sem dividir por dimensão. Isso gera **uma** série temporal monitorada, dentro das 10 gratuitas por mês do Azure Monitor (preço consultado: R$ 0,00 até 10 séries, depois R$ 0,5376/série/mês).

## 7. Identidade dos commits

O `user.email` global do Git desta máquina é um Gmail pessoal. Como o repositório é público e o prompt proíbe e-mail em material versionado, configurei **só neste repositório** o e-mail noreply do GitHub (formato `ID+usuário`, no domínio `users.noreply.github.com`). Nada foi alterado na configuração global.

## 8. Nome globalmente único do Data Factory

O nome do ADF precisa ser único no Azure inteiro. Mantive `adf-dio-dbx-dev-brs-001`. Se estiver ocupado, o script 02 falha na validação e a saída é trocar `SEQ` (ex.: `002`) no `.env`, sem inventar sufixos aleatórios que quebrariam a convenção.

## 9. Recursos que **não** foram criados

Nenhum. Não foi necessário Storage, Log Analytics, Key Vault ou IR gerenciado. O ADF usa o Azure IR automático (padrão), que não gera custo parado.

## 10. Sem instalação de ferramentas na máquina

Não instalei Azure CLI nem Python (ver ADR-000). A consulta de preços foi feita com `Invoke-RestMethod` no PowerShell contra a Azure Retail Prices API pública, sem autenticação e sem dado pessoal.
