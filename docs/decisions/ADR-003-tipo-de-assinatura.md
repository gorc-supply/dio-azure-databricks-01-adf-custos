# ADR-003 — Tipo de assinatura: avaliação gratuita (correção)

- **Data:** 29/11/2026
- **Status:** aceito; corrige a premissa usada no ADR-000 e na primeira versão da documentação

## Contexto

O projeto foi montado com a premissa de que a `Azure subscription 1` era Pay-As-You-Go, sem crédito e sem limite de gastos. A premissa veio de uma leitura errada da mensagem que apareceu na segunda tentativa de abrir a avaliação gratuita ("já existe uma conta; a avaliação é limitada a uma por cliente", com oferta de Pay-As-You-Go).

Ao conferir o portal em 29/11/2026, a assinatura aparece como **avaliação gratuita**, com **R$ 1.075,17 de crédito restante** e um aviso oferecendo upgrade para Pay-As-You-Go. A avaliação já tinha sido criada na primeira tentativa; a mensagem só dizia que não dava para abrir uma segunda.

## O que muda

| Item | Premissa anterior | Situação real |
|---|---|---|
| Tipo | Pay-As-You-Go | Avaliação gratuita (Plano do Azure, oferta de avaliação) |
| Crédito | nenhum | cerca de US$ 200 por 30 dias; R$ 1.075,17 restantes em 29/11/2026 |
| Limite de gastos | não existe | **existe**: crédito ou prazo esgotado desativa os recursos até o upgrade |
| Cartão | forma de pagamento | só verificação de identidade; sem upgrade, nada é cobrado |
| Serviços gratuitos de 12 meses | sim | sim |

## Decisão

1. Corrigir README, `docs/custos.md`, passo a passo do portal e rascunhos de portfólio.
2. **Manter** budgets (assinatura R$ 25 e grupo R$ 10), alertas, tags com `expira-em`, lista de recursos proibidos e limpeza no mesmo dia. Eles deixam de ser a única proteção, mas continuam valendo como boa prática por três motivos: o crédito é finito e precisa sobrar para os desafios com Databricks; o prazo de 30 dias corre independente do uso; e, se um dia a conta virar Pay-As-You-Go, o limite de gastos some e o budget passa a ser a única proteção.
3. **Nunca clicar em "Atualizar"** (upgrade) no portal, nem manualmente nem pela automação de prints. O `tools/screenshots/capture.py` só clica em botões de fechar aviso e nos passos do Cloud Shell; nenhum seletor aponta para upgrade.
4. Não mudar nomes, templates nem scripts: nada neles dependia do tipo de oferta. A trava de segurança continua conferindo o nome `Azure subscription 1` e o estado `Enabled`.

## Consequências

- O consumo deste desafio (≈ R$ 0,03 estimado) sai do crédito da avaliação, não do cartão.
- O ADR-000 continua válido no que diz respeito ao Azure CLI; a frase sobre o tipo de conta foi corrigida lá com referência a este ADR.
- Planejamento da série: os próximos desafios precisam caber no prazo e no crédito restantes da avaliação, ou exigem uma decisão explícita (Azure for Students, se a validação sair, ou upgrade com budget já ativo).
