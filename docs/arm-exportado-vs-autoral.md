# Template exportado × template escrito à mão

Export feito em 29/11/2026 com `az group export --name rg-dio-dbx-dev-brs-001` (Azure CLI 2.93), logo depois da implantação, pelo `05_cost_report`. O resultado sanitizado está em [`infra/exported/rg-export.json`](../infra/exported/rg-export.json) e os avisos do comando em [`evidencias/05-export-avisos.txt`](../evidencias/05-export-avisos.txt).

## Por que comparar

O portal e o `az group export` geram um ARM a partir do que existe no grupo. Parece um atalho para IaC, mas o resultado é uma fotografia, não um projeto. Comparar os dois mostra o que um template precisa ter para ser reaproveitado no Desafio 2, 3 e seguintes.

## O que o export trouxe

O grupo tinha 4 recursos (Data Factory, Action Group, alerta, dashboard) mais o budget do grupo. O export devolveu **3 recursos** e este aviso:

```text
WARNING: Export template operation completed with errors. Some resources were not exported.
ERROR: The schema of resource type 'Microsoft.DataFactory/factories' is not available.
       Resources of this type will not be exported to the template.
```

## Comparação

| Aspecto | Autoral (`infra/arm/`) | Exportado (`rg-export.json`) | Previsão confirmada? |
| --- | --- | --- | --- |
| Data Factory e pipeline | `azuredeploy.json` cria o factory com identidade gerenciada e o `pl_demo_wait` | **ausentes**: o `az group export` não tem schema para `Microsoft.DataFactory/factories` | ✘ pior que o previsto: eu esperava o pipeline com propriedades extras, ele simplesmente não vem |
| Budgets | presentes (grupo e assinatura) | ausentes: budget é recurso de extensão (`Microsoft.Consumption`) | ✔ |
| Escopo de assinatura | `budget-subscription.json` separado | não existe: o export é só do grupo | ✔ |
| Parâmetros | poucos e com significado (`factoryName`, `tags`, `budgetAmount`…) | 4 parâmetros gerados (`actionGroups_ag_dio_dbx_dev_glb_001_name`…), **sem valor padrão**: o template não roda sem um arquivo de parâmetros | ✔ (e pior: nesta versão do CLI nem o nome atual vem como padrão) |
| Referência ao ADF | `resourceId('Microsoft.DataFactory/factories', …)` dentro do mesmo deploy | vira o parâmetro `factories_adf_dio_dbx_dev_brs_001_externalid`, porque o factory ficou de fora | ✔ (com a nuance de que o ADF passou a ser "externo") |
| Tags | um objeto `tags` reaproveitado | as 7 tags repetidas literalmente em cada recurso; no dashboard aparece também `hidden-title` | ✔ |
| Dashboard | IDs montados com `resourceId()` e `resourceGroup().id` | ID do grupo e links do markdown com o Subscription ID **fixo** no texto (sanitizado para `<subscription-id>`) | ✔ |
| Alerta → Action Group | `resourceId()` | `resourceId()` com o parâmetro gerado, e `dependsOn` explícito no alerta | ✘ melhor que o previsto: aqui o export manteve a ligação correta |
| apiVersion | escolhidas e registradas no ADR-002 (`2023-01-01`, `2018-03-01`, `2022-12-01-preview`) | as mais novas que o provedor oferece: `2024-10-01-preview` (Action Group), `2026-01-01` (alerta), `2025-04-01-preview` (dashboard) | ✔ (duas delas são preview) |
| Propriedades | só o que importa | Action Group com 11 listas de receptores vazias (`smsReceivers: []`, `voiceReceivers: []`…) | ✔ |
| Dados pessoais | e-mail entra por parâmetro, arquivo local ignorado pelo Git | e-mail do Action Group vem **literal** no JSON; o `05_cost_report` sanitiza antes de gravar | ✔ |

## Conclusão

O export confirmou que ele serve como inventário, não como código-fonte. Neste grupo ele nem consegue cumprir o papel de inventário completo: o recurso principal do desafio, o Data Factory, ficou de fora. Quem dependesse só do "Exportar modelo" para recriar o ambiente perderia o factory, o pipeline e os dois budgets, e receberia um template que não roda sem montar à mão um arquivo com quatro parâmetros, um deles o ID completo de um recurso que não existe mais.

Para o Data Factory, o caminho de export é outro: o próprio ADF Studio gera o `ARMTemplateForFactory.json` em **Gerenciar > Modelo do ARM > Exportar modelo do ARM**, que é o mecanismo de CI/CD do ADF. Para a série, fico com a regra que já vinha seguindo: o template autoral é o "pedido de compra" do que deveria existir, revisado e versionado; o export é a "nota fiscal" do que de fato existe, útil para conferir desvios, nunca para reconstruir o ambiente.
