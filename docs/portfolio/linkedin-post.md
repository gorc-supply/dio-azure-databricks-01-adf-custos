# Rascunho: post no LinkedIn

> Publicar **depois** da implantação real e dos prints. Trocar `[VALOR REAL]` pelo número do `evidencias/05-custos-*.txt` (ou manter "centavos" se o Cost Management ainda estiver zerado) e anexar o print do dashboard (`images/10-dashboard.png`) ou dos budgets (`images/08-budget.png`).

---

Comecei a série de desafios de Azure Databricks da DIO, e o primeiro deles me ensinou mais sobre custo do que sobre dados.

Tentei a conta de estudante e não consegui validar. Fiquei com a avaliação gratuita: cerca de US$ 200 de crédito por 30 dias, com limite de gastos. Parece confortável, mas o crédito acaba, o prazo corre, e o botão de upgrade para Pay-As-You-Go está sempre ali, a um clique de remover o limite.

Então tratei o crédito como dinheiro de verdade e inverti a ordem. Antes de criar o Azure Data Factory, criei o budget da assinatura, com alerta de gasto real e de gasto previsto. Depois:

• nomes padronizados pelo Cloud Adoption Framework, já reservando os recursos dos próximos desafios
• tags em tudo, inclusive uma com a data em que o recurso deve ser apagado
• Data Factory, alerta, dashboard e budgets descritos em templates ARM
• scripts que rodam no Cloud Shell e apagam o ambiente no mesmo dia

Custo do desafio: [VALOR REAL]. A estimativa com os preços oficiais era de uns 3 centavos do crédito.

Vindo de almoxarifado e MRP, a analogia foi imediata: budget é controle orçamentário, tag é centro de custo, template é instrução de trabalho, crédito da avaliação é verba com prazo de validade, e upgrade sem budget seria compra sem pedido aprovado.

Repositório com tudo documentado: https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos

#Azure #DataFactory #FinOps #DIO #EngenhariaDeDados
