# Template exportado × template escrito à mão

> **Status:** o export real ainda não foi feito, porque a implantação (passos 02 e 04) depende do `az login` (ver [PENDENCIAS.md](../PENDENCIAS.md)). Quando o `05_cost_report` rodar, ele grava o template exportado e sanitizado em [`infra/exported/rg-export.json`](../infra/exported/). A tabela abaixo foi escrita a partir do comportamento documentado do `az group export` e marca o que precisa ser conferido no arquivo real.

## Por que comparar

O portal e o `az group export` geram um ARM a partir do que existe no grupo. Parece um atalho para IaC, mas o resultado é uma fotografia, não um projeto. Comparar os dois mostra o que um template precisa ter para ser reaproveitado no Desafio 2, 3 e seguintes.

## O que espero encontrar (conferir no export real)

| Aspecto | Autoral (`infra/arm/`) | Exportado (`infra/exported/rg-export.json`) | Conferido? |
|---|---|---|---|
| Parâmetros | poucos e com significado (`factoryName`, `tags`, `budgetAmount`…) | um parâmetro por nome de recurso, com o nome atual como padrão | ☐ |
| Tags | um objeto `tags` reaproveitado em todos os recursos | valores literais repetidos em cada recurso | ☐ |
| Budgets | presentes (grupo e assinatura) | **ausentes**: budget é recurso de extensão (`Microsoft.Consumption`) e o export não inclui | ☐ |
| Pipeline `pl_demo_wait` | definido como recurso filho, com descrição | provavelmente presente, mas com propriedades padrão explícitas | ☐ |
| Dashboard | IDs montados com `resourceId()` e `resourceGroup().id` | IDs fixos com o Subscription ID (sanitizado para `<subscription-id>`) | ☐ |
| Alerta e Action Group | referência ao ADF e ao AG por `resourceId()` | IDs completos fixos | ☐ |
| `dependsOn` | explícito onde importa | gerado automaticamente ou ausente | ☐ |
| apiVersion | escolhida e registrada no ADR-002 | a que o provedor devolver, às vezes preview | ☐ |
| Escopo de assinatura | `budget-subscription.json` separado | não existe: o export é só do grupo | ☐ |
| Segredos/dados pessoais | e-mail entra por parâmetro, arquivo local ignorado | e-mail do Action Group vem **literal** no JSON (o 05 sanitiza antes de gravar) | ☐ |

## Conclusão (provisória)

O export é útil para descobrir propriedades que eu não conhecia e para auditar o que realmente está implantado. O template autoral é o que dá para versionar, revisar num pull request e reaplicar com outro sufixo no próximo desafio. Na prática, uso o export como "nota fiscal" do que existe e o autoral como "pedido de compra" do que deveria existir. A diferença entre os dois é o desvio a investigar.

Depois do export real, substituir os ☐ por ✔ ou ✘ e ajustar o texto onde a previsão não se confirmar.
