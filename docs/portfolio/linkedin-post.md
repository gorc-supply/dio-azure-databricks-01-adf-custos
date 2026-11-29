# Rascunho: post no LinkedIn

> Publicar **depois** da implantação real e dos prints. Trocar `[VALOR REAL]` pelo número do `evidencias/05-custos-*.txt` (ou manter "centavos" se o Cost Management ainda estiver zerado) e anexar o print do dashboard (`images/10-dashboard.png`) ou dos budgets (`images/08-budget.png`).

---

Comecei a série de desafios de Azure Databricks da DIO, e o primeiro deles me ensinou mais sobre custo do que sobre dados.

Tentei a conta de estudante e não consegui validar. Tentei a avaliação gratuita e o Azure disse que eu já era cliente. Fiquei com uma assinatura Pay-As-You-Go: sem crédito, sem limite de gastos, cartão cadastrado.

Então inverti a ordem. Antes de criar o Azure Data Factory, criei o budget da assinatura, com alerta de gasto real e de gasto previsto. Depois:

• nomes padronizados pelo Cloud Adoption Framework, já reservando os recursos dos próximos desafios
• tags em tudo, inclusive uma com a data em que o recurso deve ser apagado
• Data Factory, alerta, dashboard e budgets descritos em templates ARM
• scripts que rodam no Cloud Shell e apagam o ambiente no mesmo dia

Custo do desafio: [VALOR REAL]. A estimativa com os preços oficiais era de uns 3 centavos.

Vindo de almoxarifado e MRP, a analogia foi imediata: budget é controle orçamentário, tag é centro de custo, template é instrução de trabalho, e Pay-As-You-Go sem limite é compra sem pedido aprovado.

Repositório com tudo documentado: https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos

#Azure #DataFactory #FinOps #DIO #EngenhariaDeDados
