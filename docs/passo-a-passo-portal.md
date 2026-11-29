# Passo a passo pelo portal

Este é o caminho equivalente aos scripts, feito clicando no [portal do Azure](https://portal.azure.com). Serve para entender o que cada script faz por baixo e para quem prefere a interface. No projeto, os recursos foram (ou serão) criados pelos scripts e templates ARM; o portal fica para **olhar** e tirar os prints.

Em cada passo, o print correspondente está indicado entre colchetes (lista completa em [images/CHECKLIST-PRINTS.md](../images/CHECKLIST-PRINTS.md)).

## 1. Conferir a assinatura [01]

**Assinaturas > Azure subscription 1 > Visão geral.** Confirmar status **Ativo**, plano **Plano do Azure** e o painel de serviços gratuitos. É aqui que dá para ver o crédito restante da avaliação gratuita (R$ 1.075,17 quando conferi) e o aviso de upgrade para Pay-As-You-Go. **Não clique em "Atualizar"**: o upgrade remove o limite de gastos.

Equivale a: `az account show --query "{nome:name, estado:state}" -o table`.

## 2. Budget da assinatura (antes de qualquer recurso)

**Gerenciamento de Custos + Cobrança > Gerenciamento de Custos > Orçamentos > Adicionar**, com o escopo na assinatura:

- Nome `budget-dio-dbx-sub-glb-000`, redefinição **Mensal**, valor **25** (R$).
- Alertas: 50%, 80% e 100% **Real** e 100% **Previsto**, para o e-mail da conta, idioma português.

Equivale ao `budget-subscription.json` (deploy de assinatura no `04_monitoring`).

## 3. Grupo de recursos com tags [02]

**Grupos de recursos > Criar.** Nome `rg-dio-dbx-dev-brs-001`, região **(South America) Brazil South**. Na aba **Marcas**, as sete tags: `projeto`, `ambiente`, `dono`, `centro-de-custo`, `desafio`, `criado-via`, `expira-em` (data da limpeza).

Equivale ao `az group create` do `02_deploy_infra`.

## 4. Data Factory [03]

**Criar um recurso > Data Factory.** Grupo `rg-dio-dbx-dev-brs-001`, nome `adf-dio-dbx-dev-brs-001`, região Brazil South, versão V2. Na aba **Configuração do Git**, marcar "Configurar o Git mais tarde". Em **Rede**, deixar o ponto de extremidade público e **não** criar Integration Runtime gerenciado com VNet. Repetir as tags.

Depois de criado, a **Visão geral** mostra o botão **Iniciar estúdio**. A identidade gerenciada atribuída pelo sistema já vem ativada.

## 5. Pipeline `pl_demo_wait` [04]

No **ADF Studio > Autor**, **+ > Pipeline**. Nome `pl_demo_wait`. Na aba **Variáveis**, criar `status` (String). Arrastar uma atividade **Aguardar** (`wait_curto`, 5 segundos) e uma **Definir variável** (`set_status`, valor `@concat('ok-', pipeline().RunId)`), ligadas pela saída de sucesso. **Publicar tudo.**

Equivale ao recurso `factories/pipelines` do `azuredeploy.json`.

## 6. Execuções [05]

**Adicionar gatilho > Disparar agora**, três vezes. Em **Monitorar > Execuções de pipeline**, as três aparecem com status **Êxito**. O botão de consumo de cada execução mostra quantas execuções de atividade ela gerou (2).

Equivale ao `03_run_pipeline 3`.

## 7. Métricas [06]

No Data Factory, **Monitoramento > Métricas**. Métrica **Succeeded pipeline runs metrics** (soma) e **Failed pipeline runs metrics**, intervalo de 24 h. As métricas levam alguns minutos para aparecer.

## 8. Action Group e alerta [07]

**Monitor > Alertas > Grupos de ações > Criar.** Nome `ag-dio-dbx-dev-glb-001`, nome de exibição `ag-diodbx`, notificação por e-mail.

**Monitor > Alertas > Criar > Regra de alerta.** Escopo: o Data Factory. Condição: **Failed pipeline runs metrics**, soma, maior que 0, janela de 5 minutos. Ação: o grupo acima. Severidade 2. Nome `alert-adf-falhas-dio-dbx-dev-brs-001`.

## 9. Budget do grupo [08]

Igual ao passo 2, mas com escopo no grupo `rg-dio-dbx-dev-brs-001`, nome `budget-dio-dbx-dev-brs-001`, valor 10, e o Action Group selecionado nos alertas. Na lista de **Orçamentos** aparecem os dois.

## 10. Análise de custos [09]

No grupo, **Gerenciamento de custos > Análise de custo**. Agrupar por **Nome do serviço**. Logo depois do deploy o gráfico fica zerado: o dado de custo atrasa algumas horas.

## 11. Dashboard [10]

**Painel > Criar > Personalizado.** Tiles: um Markdown com atalhos para a análise de custo e os budgets, dois gráficos de métrica do ADF (sucesso e falha), a lista de recursos do grupo e um gráfico de execuções de atividade. **Compartilhar** no grupo `rg-dio-dbx-dev-brs-001` para virar recurso `Microsoft.Portal/dashboards`, com o nome `dash-dio-dbx-dev-brs-001`.

O dashboard do projeto vem pronto do `monitoring.json`. Para achar: **Painel > Procurar todos os painéis > "DIO Databricks 01 - ADF e custos"**.

## 12. Implantações e exportar modelo [11]

No grupo, **Configurações > Implantações**: cada execução dos scripts deixa um registro (`adf-…`, `monitoring-…`). **Automação > Exportar modelo** mostra o ARM gerado pelo Azure, que é o que comparo em [arm-exportado-vs-autoral.md](arm-exportado-vs-autoral.md).

## 13. Cloud Shell [12]

Antes da primeira vez, o provider `Microsoft.CloudShell` precisa estar registrado na assinatura (**Assinatura > Provedores de recursos > Microsoft.CloudShell > Registrar**, gratuito). O `01_setup` rodado localmente já faz isso.

Ícone `>_` na barra superior, ou [shell.azure.com](https://shell.azure.com). Escolher **Bash** e, no painel inicial, **"Não é necessária uma conta de armazenamento"** (*No storage account required*), que abre uma sessão efêmera. Depois:

```bash
git clone https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos.git
cd dio-azure-databricks-01-adf-custos
bash scripts/cloudshell/01_setup.sh
az resource list -g rg-dio-dbx-dev-brs-001 -o table
```

## 14. Limpeza [13]

`bash scripts/cloudshell/99_cleanup.sh` (ou **Grupo de recursos > Excluir grupo de recursos**, digitando o nome). Depois, em **Grupos de recursos**, o grupo do desafio não aparece mais, e em **Orçamentos** da assinatura o budget de R$ 25 continua lá.
