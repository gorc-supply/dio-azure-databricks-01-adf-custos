# Referências

Consultadas em 29/11/2026, principalmente pelo Microsoft Learn.

## ARM templates (apiVersion e propriedades)

- [Microsoft.DataFactory/factories](https://learn.microsoft.com/azure/templates/microsoft.datafactory/factories) — `2018-06-01`, identidade, `publicNetworkAccess`
- [Microsoft.Insights/actionGroups](https://learn.microsoft.com/azure/templates/microsoft.insights/actiongroups) — `2023-01-01`
- [Microsoft.Insights/metricAlerts](https://learn.microsoft.com/azure/templates/microsoft.insights/metricalerts) — `2018-03-01`, `SingleResourceMultipleMetricCriteria`
- [Microsoft.Consumption/budgets](https://learn.microsoft.com/azure/templates/microsoft.consumption/budgets) — escopos de grupo e assinatura, notificações (máx. 5), `startDate` no 1º dia do mês
- [Microsoft.Portal/dashboards](https://learn.microsoft.com/azure/templates/microsoft.portal/dashboards)
- [Estrutura de um dashboard do Azure](https://learn.microsoft.com/azure/azure-portal/azure-portal-dashboards-structure) — `MetricsChartPart`, `MarkdownPart`, tag `hidden-title`
- [Criar dashboards programaticamente](https://learn.microsoft.com/azure/azure-portal/azure-portal-dashboards-create-programmatically)
- [Deploy em escopo de assinatura](https://learn.microsoft.com/azure/azure-resource-manager/templates/deploy-to-subscription)
- [What-if de implantações ARM](https://learn.microsoft.com/azure/azure-resource-manager/templates/deploy-what-if)

## Azure CLI e Cloud Shell

- [az datafactory pipeline (extensão)](https://learn.microsoft.com/cli/azure/datafactory/pipeline) — `create-run`
- [az datafactory pipeline-run](https://learn.microsoft.com/cli/azure/datafactory/pipeline-run) — `show`
- [Quickstart: Data Factory com Azure CLI](https://learn.microsoft.com/azure/data-factory/quickstart-create-data-factory-azure-cli)
- [az group export](https://learn.microsoft.com/cli/azure/group#az-group-export)
- [Cloud Shell sem conta de armazenamento](https://learn.microsoft.com/azure/cloud-shell/get-started/ephemeral)
- [Instalar o Azure CLI no Windows](https://learn.microsoft.com/cli/azure/install-azure-cli-windows)

## Monitoramento

- [Métricas suportadas por Microsoft.DataFactory/factories](https://learn.microsoft.com/azure/azure-monitor/reference/supported-metrics/microsoft-datafactory-factories-metrics) — `PipelineSucceededRuns`, `PipelineFailedRuns`
- [Referência de monitoramento do Data Factory](https://learn.microsoft.com/azure/data-factory/monitor-data-factory-reference)

## Custos e cobrança

- [Preços do Data Factory (pipelines)](https://azure.microsoft.com/pricing/details/data-factory/data-pipeline/)
- [Azure Retail Prices API](https://learn.microsoft.com/rest/api/cost-management/retail-prices/azure-retail-prices) — fonte dos números em `docs/custos.md`
- [Entendendo a cobrança do Data Factory com exemplos](https://learn.microsoft.com/azure/data-factory/pricing-concepts)
- [Planejar e gerenciar custos do Data Factory](https://learn.microsoft.com/azure/data-factory/plan-manage-costs)
- [FinOps aplicado ao Data Factory](https://learn.microsoft.com/azure/data-factory/apply-finops)
- [Tutorial: criar e gerenciar budgets](https://learn.microsoft.com/azure/cost-management-billing/costs/tutorial-acm-create-budgets)
- [Cost Management Query API](https://learn.microsoft.com/rest/api/cost-management/query/usage)
- [Preços do Azure Monitor](https://azure.microsoft.com/pricing/details/monitor/) — 10 séries de alerta de métrica e 1.000 e-mails gratuitos por mês
- [Serviços gratuitos do Azure](https://azure.microsoft.com/pricing/free-services/)
- [Conta gratuita do Azure (avaliação)](https://azure.microsoft.com/free/)
- [Azure for Students](https://azure.microsoft.com/free/students/)

## Governança e nomenclatura

- [Abreviações recomendadas do Cloud Adoption Framework](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-abbreviations)
- [Definir convenção de nomes (CAF)](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-naming)
- [Estratégia de tags (CAF)](https://learn.microsoft.com/azure/cloud-adoption-framework/ready/azure-best-practices/resource-tagging)
- [Regras de nome de recursos do Azure](https://learn.microsoft.com/azure/azure-resource-manager/management/resource-name-rules)
