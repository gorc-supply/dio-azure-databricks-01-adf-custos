# Custos: como o Data Factory cobra e quanto este desafio custa

Preços consultados em 29/11/2026 na [Azure Retail Prices API](https://learn.microsoft.com/rest/api/cost-management/retail-prices/azure-retail-prices) (região Brazil South, moeda BRL e USD), que é a mesma fonte da [página oficial de preços do Data Factory](https://azure.microsoft.com/pricing/details/data-factory/data-pipeline/). A saída bruta está em [`evidencias/precos-retail-api.txt`](../evidencias/precos-retail-api.txt). Preço de varejo, sem impostos; o valor em R$ pode variar com o câmbio usado pela Microsoft no mês. Na minha conta (avaliação gratuita), esse consumo é abatido do crédito da avaliação, não cobrado no cartão.

## Como o ADF cobra

O Data Factory não tem uma máquina ligada esperando trabalho. Ele cobra por uso, em medidores separados:

| Medidor (Azure IR) | Quando conta | US$ | R$ |
|---|---|---|---|
| Orquestração | cada execução de atividade, de gatilho e de debug | 1,00 / 1.000 execuções | 5,3758 / 1.000 |
| Movimentação de dados (Copy) | DIU-hora, arredondado por minuto | 0,25 / DIU-hora | 1,3440 / DIU-hora |
| Atividade de pipeline (Lookup, Get Metadata, Delete…) | hora de execução | 0,005 / hora | 0,0269 / hora |
| Atividade externa (Databricks, stored procedure…) | hora de execução | 0,00025 / hora | 0,0013 / hora |
| Operações de leitura/gravação | criar, editar, ler entidades | 0,50 / 50.000 | 2,6879 / 50.000 |
| Operações de monitoramento | registros de execução consultados | 0,25 / 50.000 | 1,3440 / 50.000 |
| **Pipeline inativo** | pipeline sem gatilho e **sem nenhuma execução no mês** | 0,80 / mês | 4,3007 / mês |

Os outros tipos de Integration Runtime (self-hosted, VNet gerenciada, SSIS) têm preços próprios, bem mais altos no caso da VNet gerenciada (R$ 5,3758 por **hora** de atividade de pipeline). Por isso eles estão na lista de proibidos deste desafio.

Data Flows (Spark gerenciado) são cobrados por vCore-hora e são o item que costuma assustar na fatura. Não usei.

## Por que um factory parado praticamente não custa

Criar o factory não liga nada. Sem execução, não há orquestração, DIU nem atividade. Sobra só a cobrança de pipeline inativo, que existe para quem deixa pipeline esquecido: um pipeline que passa o mês inteiro sem rodar e sem gatilho custa R$ 4,30 naquele mês. Para este desafio isso não acontece porque o grupo é apagado no mesmo dia, mas é exatamente o tipo de custo pequeno e silencioso que se acumula quando ninguém limpa o ambiente.

## Quanto custou este desafio

**Número real: ainda não publicado.** Os passos 01 a 05 rodaram em 29/11/2026, com 3 execuções do pipeline entre 14h09 e 14h10 (UTC). Na consulta das 14h16, o Cost Management não tinha nenhuma linha de custo para o grupo nem para a assinatura, e os budgets mostravam gasto atual de R$ 0,00 (moeda BRL confirmada pelo próprio budget). Os dados de custo atrasam várias horas (em geral de 8 a 24), então isso é o esperado. O valor real entra aqui quando a Análise de custos da assinatura mostrar a linha do Data Factory.

**Estimativa** para 3 execuções do `pl_demo_wait`:

| Item | Conta | R$ |
|---|---|---|
| Orquestração | 3 execuções × 2 atividades (Wait + Set Variable) = 6 execuções de atividade → 6 ÷ 1.000 × 5,3758 | 0,0323 |
| Atividade de pipeline | Wait e Set Variable são atividades de controle; não entram neste medidor | 0,0000 |
| Leitura/gravação | ~10 operações (factory, pipeline, publicação) → 10 ÷ 50.000 × 2,6879 | 0,0005 |
| Monitoramento | ~60 consultas de status → 60 ÷ 50.000 × 1,3440 | 0,0016 |
| Alerta de métrica | 1 série temporal; as 10 primeiras por mês são gratuitas | 0,0000 |
| E-mails do Action Group | os 1.000 primeiros por mês são gratuitos | 0,0000 |
| Dashboard e budgets | sem cobrança | 0,0000 |
| **Total estimado** | | **≈ R$ 0,03** |

Com as 2 execuções extras que o prompt de prints pode usar, o total vai para cerca de R$ 0,06. Para ter ideia de escala: seriam precisas umas 300 execuções desse pipeline por mês para chegar a R$ 3.

## Os três tipos de assinatura que eu enfrentei

| | Azure for Students | Avaliação gratuita (a minha) | Pay-As-You-Go (oferecido no upgrade) |
| --- | --- | --- | --- |
| Crédito | US$ 100 por 12 meses | cerca de US$ 200 por 30 dias (R$ 1.075,17 restantes no portal em 29/11/2026) | nenhum |
| Cartão | não pede | pede, só para verificar identidade; sem upgrade, nada é cobrado | obrigatório, é a forma de pagamento |
| Limite de gastos | sim: acabou o crédito, os recursos param | **sim**: acabou o crédito ou o prazo, os recursos são desativados até o upgrade | **não existe** |
| Serviços gratuitos | conjunto próprio para estudantes | 12 meses + sempre gratuitos | 12 meses (continuam após o upgrade) + sempre gratuitos |
| Situação | o e-mail da UPE é conta corporativa do tenant da universidade e não é aceito direto; com conta pessoal + verificação acadêmica, a validação ficou em análise | criada na primeira tentativa; a mensagem "uma por cliente" na segunda tentativa só dizia que ela já existia | não contratado: nunca cliquei em "Atualizar" |

Os serviços gratuitos de 12 meses cobrem quantidades fixas de alguns serviços (VMs B1s, armazenamento, banco SQL etc.). O que passa da quantidade, ou o que não está na lista, é cobrado normalmente. Não consegui confirmar se o Data Factory aparece na lista de gratuitos da minha conta (a [página de serviços gratuitos](https://azure.microsoft.com/pricing/free-services/) carrega a lista por script); por isso tratei tudo como consumo que sai do crédito. A conferência fica como pendência no portal em **Assinatura > Serviços gratuitos**.

A diferença que mais importa é o limite de gastos. Na avaliação e no Students, o pior cenário é o crédito acabar e os recursos pararem. No Pay-As-You-Go, o pior cenário é a fatura do cartão, e o budget só avisa, não bloqueia. Hoje estou no primeiro caso; os budgets e a limpeza estão aqui como boa prática e como preparação para quando a conta virar paga.

Na prática, a avaliação também tem um custo: crédito queimado à toa é orçamento que falta no desafio do Databricks, e o prazo de 30 dias corre independente do uso.

## Como não queimar o crédito nem levar susto depois do upgrade

- [ ] **Nunca clicar em "Atualizar"** no aviso de upgrade do portal. Upgrade é decisão consciente, com budget já configurado.
- [ ] **Budget na assinatura** criado antes de qualquer recurso (aqui: `budget-dio-dbx-sub-glb-000`, R$ 25/mês, permanente).
- [ ] **Alertas em 50%, 80% e 100% do real e 100% do previsto**, para o e-mail que eu leio de verdade. O previsto é o mais útil: avisa antes de acontecer.
- [ ] **Budget por grupo de recursos** para cada desafio (aqui: R$ 10), que morre junto com o grupo.
- [ ] **Tags em tudo**, com `expira-em` preenchida. Antes de fechar o dia, filtrar recursos por `expira-em` ≤ hoje.
- [ ] **Lista de proibidos** fixada: VM, Storage (inclusive a do Cloud Shell), Log Analytics/diagnostic settings, IR gerenciado/VNet, Databricks, Key Vault, IP público, Marketplace. Precisou de algo fora da lista? Primeiro ADR, depois preço, depois recurso.
- [ ] **Cloud Shell sem conta de armazenamento** (sessão efêmera).
- [ ] **What-if antes de cada deploy**, para ver exatamente o que vai ser criado.
- [ ] **Limpeza no mesmo dia** com `99_cleanup` e conferência com `az group exists`.
- [ ] **Olhar a Análise de custos no dia seguinte**, porque o dado chega atrasado.
