# ADR-001 — Região: Brazil South (`brazilsouth`, código `brs`)

- **Data:** 2026-11-29
- **Status:** aceito

## Contexto

O desafio cria um Azure Data Factory, um alerta de métrica, um Action Group, um dashboard e budgets. A série vai continuar com Databricks, Storage (Data Lake) e Key Vault.

## Opções

| Região | Prós | Contras |
|---|---|---|
| Brazil South | latência baixa a partir de PE; dados no Brasil (LGPD, e é o cenário real de uma indústria brasileira); ADF disponível | algumas famílias de VM/serviços custam mais que nos EUA |
| East US | geralmente a mais barata e com tudo disponível primeiro | dados fora do país; latência maior; não conversa com o cenário real |

## Evidência de preço (Azure Retail Prices API, consultada em 2026-11-29)

Para o ADF, o medidor que este desafio usa tem o **mesmo preço** em Brazil South e no preço base em US$: orquestração no Azure IR = US$ 1,00 por 1.000 execuções de atividade (R$ 5,3758 em BRL). Ou seja, para este desafio a região não muda o custo.

## Decisão

Brazil South para tudo que é regional. Recursos globais (Action Group, budgets) usam o código `glb` no nome.

## Consequências

- Nos desafios com Databricks, rever o preço de DBU/VM em Brazil South antes de criar o workspace. Se a diferença for grande, abrir um ADR específico (pode ser razoável usar East US só para compute de laboratório).
- O código `brs` entra em todos os nomes regionais (`rg-dio-dbx-dev-brs-001`).
