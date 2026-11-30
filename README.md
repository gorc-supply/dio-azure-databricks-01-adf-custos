# Azure Data Factory com governança de custos numa conta de avaliação gratuita

> **Série DIO Azure Databricks:** **1 · custos** (este) · [2 · redundância](https://github.com/gorc-supply/dio-azure-databricks-02-adf-redundancia) · [3 · notebooks e DevOps](https://github.com/gorc-supply/dio-azure-databricks-03-notebooks-devops) · [4 · ADF no Azure DevOps](https://github.com/gorc-supply/dio-azure-databricks-04-adf-devops)

DIO · Azure Databricks · Desafio 1

> **In English.** First challenge of a DIO series on Azure Databricks. I set up an Azure Data Factory with a small test pipeline, an Azure Monitor alert, a portal dashboard and two cost budgets, all described as ARM templates and deployed with Azure CLI scripts that run in Cloud Shell. My subscription is an Azure free trial (about US$ 200 of credit for 30 days, with a spending limit), so the project was designed to cost a few cents of that credit, with strict naming, tagging, budgets and same-day cleanup kept as good practice for when the account becomes Pay-As-You-Go.

> **Status (29/11/2026):** implantação real feita (scripts 01 a 05, 3 execuções do pipeline, todas com sucesso), 13 prints capturados e verificados, e ambiente limpo no mesmo dia: o grupo do desafio foi apagado e só o budget da assinatura continua. Falta só o custo medido, que o Cost Management ainda não tinha publicado. Detalhes em [PENDENCIAS.md](PENDENCIAS.md). Nenhum número deste README foi inventado: onde ainda não há medição, está escrito "estimativa".

## Sobre o desafio

A DIO pediu uma visão prática do ambiente Azure com foco em configurar o Azure Data Factory e preparar o terreno para monitorar uso e custo: estrutura de assinatura, grupo de recursos, nomenclatura, dashboard, métricas e alertas de custo, templates ARM, Cloud Shell e o caminho do recurso criado até o dado de consumo aparecendo na tela.

Meu objetivo foi um pouco além de "criar um Data Factory". Eu queria sair daqui com uma base que servisse para a série inteira: um padrão de nomes que já reserva os recursos dos próximos desafios, tags que deixam o custo rastreável, um budget que fica de vigia na assinatura e scripts que recriam e apagam tudo em minutos.

## Estruturação da assinatura

A DIO sugere a conta gratuita de estudante. Não deu certo para mim, e o caminho até a assinatura que tenho hoje mudou a forma como montei o projeto.

Primeiro tentei o Azure for Students com o e-mail institucional da UPE. O cadastro direto não é aceito, porque o e-mail da universidade é uma conta corporativa do tenant da instituição. Usei então uma conta Microsoft pessoal com verificação acadêmica, e a validação não foi concluída: ficou em análise no suporte.

Depois fui para a avaliação gratuita, com cerca de US$ 200 de crédito por 30 dias. Numa segunda tentativa, o Azure respondeu que eu já tinha uma conta e que a avaliação é limitada a uma por cliente, oferecendo Pay-As-You-Go. Entendi errado na hora: achei que a avaliação tinha sido recusada. Na verdade, ela já tinha sido criada na primeira tentativa, e a mensagem só dizia que eu não podia abrir uma segunda.

O resultado é a assinatura `Azure subscription 1`, uma **avaliação gratuita** cobrada em reais. Quando conferi no portal, em 29/11/2026, o crédito restante era de R$ 1.075,17, e o portal oferecia o upgrade para Pay-As-You-Go. A avaliação tem limite de gastos: o consumo sai do crédito, e quando o crédito acaba ou os 30 dias passam, os recursos são desativados. Sem upgrade, nada é cobrado no cartão, que serviu só para verificar identidade. Junto com a conta vêm os serviços gratuitos de 12 meses.

Mesmo assim, montei o projeto como se o dinheiro fosse meu, por três motivos. O crédito é finito e tem prazo, e os próximos desafios, com Databricks, consomem bem mais do que um Data Factory. O botão de upgrade fica a um clique, e depois dele o limite de gastos deixa de existir. E a disciplina que protege uma conta paga é a mesma que eu quero mostrar no portfólio. Por isso eu nunca clico em "Atualizar" no portal, e o primeiro recurso que crio não é o Data Factory, é o budget da assinatura. Defini uma lista fechada do que pode ser criado, uma lista do que é proibido (VM, Storage, Log Analytics, Integration Runtime gerenciado, Databricks, Key Vault, IP público, Marketplace), uma tag com a data de expiração em todo recurso e um script de limpeza que roda no mesmo dia.

## Arquitetura

```mermaid
flowchart TD
    SUB["Assinatura: Azure subscription 1<br/>Avaliação gratuita, BRL"]
    BSUB["Budget da assinatura<br/>budget-dio-dbx-sub-glb-000<br/>R$ 25/mês · permanente"]
    RG["Grupo de recursos<br/>rg-dio-dbx-dev-brs-001<br/>Brazil South · 7 tags"]
    ADF["Data Factory<br/>adf-dio-dbx-dev-brs-001<br/>identidade gerenciada"]
    PL["Pipeline pl_demo_wait<br/>Wait → Set Variable"]
    AL["Alerta de métrica<br/>PipelineFailedRuns > 0"]
    AG["Action Group<br/>ag-dio-dbx-dev-glb-001 · e-mail"]
    BRG["Budget do grupo<br/>budget-dio-dbx-dev-brs-001<br/>R$ 10/mês"]
    DASH["Dashboard<br/>dash-dio-dbx-dev-brs-001"]

    SUB --> BSUB
    SUB --> RG
    RG --> ADF --> PL
    RG --> AL
    RG --> AG
    RG --> BRG
    RG --> DASH
    AL -- dispara --> AG
    BRG -- notifica --> AG
    ADF -. métricas .-> AL
    ADF -. métricas .-> DASH
```

O budget da assinatura fica fora do grupo de propósito: quando eu apagar o grupo no fim do desafio, ele continua vigiando a conta para os próximos.

## Passo a passo

Fiz tudo por código (ARM + Azure CLI) e uso o portal para conferir e documentar. O caminho equivalente clicando no portal está em [docs/passo-a-passo-portal.md](docs/passo-a-passo-portal.md).

**1. Conferir a assinatura.** Antes de qualquer coisa, o `01_setup` confere se a assinatura ativa é a `Azure subscription 1` e se está habilitada, registra os providers necessários e instala a extensão `datafactory` do Azure CLI. Todo script que cria recurso começa com essa mesma trava.

![Visão geral da assinatura no portal, com status ativo e o painel de serviços gratuitos](images/01-assinatura.png)
*A avaliação gratuita: o aviso de crédito de US$ 200 que expira em 30 dias, o botão verde "Atualizar" (o upgrade para Pay-As-You-Go, que eu não clico) e os serviços gratuitos de 12 meses ainda zerados.*

**2. Grupo de recursos e Data Factory.** O `02_deploy_infra` cria o grupo `rg-dio-dbx-dev-brs-001` com as sete tags e implanta o [azuredeploy.json](infra/arm/azuredeploy.json): o Data Factory com identidade gerenciada e o pipeline `pl_demo_wait`. Antes de criar, roda `validate` e `what-if`.

![Grupo de recursos com as tags expandidas](images/02-grupo-recursos-tags.png)
*As sete tags do grupo, inclusive `expira-em : 2026-11-29`, e os quatro recursos do desafio. O grupo tem `criado-via : azure-cli` porque nasceu no `az group create`; os recursos têm `arm-template`.*

![Visão geral do Data Factory](images/03-adf-visao-geral.png)
*O factory em Brazil South. Parado, ele não gera custo de execução.*

**3. O pipeline.** É de propósito o menor pipeline possível: uma espera de 5 segundos e uma atividade que grava o ID da execução numa variável. Não lê nem grava dado, não tem linked service nem dataset. Ele existe para gerar execuções e métricas.

![Pipeline pl_demo_wait no ADF Studio](images/04-adf-studio-pipeline.png)
*Duas atividades de controle ligadas pela saída de sucesso.*

**4. Execuções.** O `03_run_pipeline 3` dispara três execuções e espera cada uma terminar.

![Execuções do pipeline no monitor do ADF Studio](images/05-adf-execucoes.png)
*As três execuções disparadas pelo script, todas com sucesso, de 13 a 14 segundos cada. Cada uma conta como duas execuções de atividade na cobrança.*

![Métricas de execuções com sucesso e falha](images/06-metricas.png)
*Métricas nativas do ADF nas últimas 24 h: 3 execuções com sucesso, 0 com falha. Sem Log Analytics, sem custo de ingestão de log. O aviso no canto mostra o crédito restante da avaliação: R$ 1.075,17.*

**5. Monitoramento e custos.** O `04_monitoring` implanta o [monitoring.json](infra/arm/monitoring.json) no grupo (Action Group, alerta, budget de R$ 10 e dashboard) e o [budget-subscription.json](infra/arm/budget-subscription.json) na assinatura. O e-mail dos alertas é lido da conta logada na hora e só existe em arquivos locais ignorados pelo Git.

![Regra de alerta e grupo de ações](images/07-alerta.png)
*Qualquer execução com falha em 5 minutos dispara um e-mail pelo `ag-dio-dbx-dev-glb-001`. O portal estima US$ 0,10/mês para a única série monitorada, mas a tabela de preços (Retail Prices API) dá as 10 primeiras séries do mês de graça; o valor real aparece na Análise de custos.*

![Lista de orçamentos com os dois budgets](images/08-budget.png)
*Os dois budgets no escopo da assinatura: o do grupo (R$ 10) e o da assinatura (R$ 25), ambos mensais e com gasto avaliado de R$ 0,00 no dia. Cada um avisa em 50%, 80% e 100% do real e em 100% do previsto.*

![Análise de custo do grupo de recursos](images/09-analise-custos.png)
*No dia do deploy, o portal não conseguia carregar a análise de custo do grupo ("Não é possível carregar", nas duas tentativas), e a API de custos também não tinha nenhuma linha. É o atraso do dado de custo numa assinatura recém-usada; o consumo real fica para a conferência do dia seguinte, na visão da assinatura.*

![Dashboard personalizado do desafio](images/10-dashboard.png)
*O painel criado pelo `monitoring.json`, sem nenhum clique: atalhos de custo, 3 execuções com sucesso e 0 com falha, 6 execuções de atividade e a lista de recursos do grupo.*

**6. IaC e Cloud Shell.** Cada deploy deixa um registro no grupo. Os scripts rodam no Cloud Shell em sessão efêmera, sem conta de armazenamento.

![Implantações do grupo de recursos](images/11-arm-template.png)
*As duas implantações de grupo feitas pelos templates (`adf-…` e `monitoring-…`), ambas concluídas em cerca de 10 segundos. O budget da assinatura é uma implantação de escopo de assinatura e não aparece aqui.*

![Cloud Shell rodando os scripts do projeto](images/12-cloud-shell.png)
*Cloud Shell em sessão efêmera, sem conta de armazenamento: `git clone` do repositório público, `01_setup.sh` conferindo a assinatura e os providers, e a lista dos recursos do grupo. A lista usa o endpoint REST do grupo porque o `az resource list` demorou a enxergar os recursos recém-criados.*

## Nomenclatura e tags

Usei as abreviações do Cloud Adoption Framework no formato `<tipo>-<projeto>-<ambiente>-<região>-<sequencial>`. O sequencial é o número do desafio, então o Desafio 2 vai morar em `rg-dio-dbx-dev-brs-002` e já tem nomes reservados para Storage (`stdiodbxdevbrs002`), Databricks (`dbw-dio-dbx-dev-brs-002`) e Key Vault (`kv-dio-dbx-dev-brs-002`). A escolha de Brazil South está no [ADR-001](docs/decisions/ADR-001-regiao.md).

As tags obrigatórias são `projeto`, `ambiente`, `dono`, `centro-de-custo`, `desafio`, `criado-via` e `expira-em`. Detalhes e o porquê de cada uma em [docs/nomenclatura.md](docs/nomenclatura.md).

## Infraestrutura como código

São quatro templates em [infra/arm/](infra/arm/): `azuredeploy.json` (ADF e pipeline), `monitoring.json` (alerta, Action Group, budget do grupo e dashboard), `budget-subscription.json` (escopo de assinatura) e `dashboard.json` (o painel isolado). Cada um tem um arquivo `*.parameters.example.json` versionado; os parâmetros reais ficam em `*.parameters.local.json`, fora do Git. As versões de API foram conferidas no Microsoft Learn e estão registradas no [ADR-002](docs/decisions/ADR-002-decisoes-tecnicas.md).

Além do `validate` e do `what-if` dentro dos scripts, há uma checagem offline (`node scripts/validate-arm-offline.js`) que confere JSON, parâmetros, versões de API, limites dos budgets e regras de nome. O resultado está em [evidencias/validacao-offline.txt](evidencias/validacao-offline.txt).

Depois do deploy, o `05_cost_report` exporta o template do grupo com `az group export`. A comparação entre o exportado e o escrito à mão está em [docs/arm-exportado-vs-autoral.md](docs/arm-exportado-vs-autoral.md). O resultado foi mais revelador do que eu esperava: o `az group export` devolveu só 3 dos 4 recursos, porque não tem schema para `Microsoft.DataFactory/factories`. O recurso principal do desafio simplesmente não vem, nem os budgets. O que veio tem parâmetros sem valor padrão, Subscription ID fixo nos links do dashboard e o e-mail do Action Group em texto puro. O export serve para conferir o que existe; para recriar o ambiente, só o template autoral.

## Monitoramento e custos

O Data Factory cobra por uso, não por estar ligado. Para este desafio, o medidor que importa é a orquestração: R$ 5,3758 a cada mil execuções de atividade em Brazil South (US$ 1,00), segundo a Azure Retail Prices API, que é a mesma fonte da página oficial de preços. Três execuções do pipeline geram seis execuções de atividade, o que dá cerca de R$ 0,03. Alerta de métrica (uma série, dentro das dez gratuitas), e-mails, dashboard e budgets não geram cobrança nesse volume.

**Consumo real:** as 3 execuções rodaram às 14h09–14h10 (UTC) de 29/11/2026, cada uma com cerca de 13 segundos ([evidencias/03-execucoes-pipeline.txt](evidencias/03-execucoes-pipeline.txt)). Na consulta das 14h16, o Cost Management ainda não tinha nenhuma linha de custo, nem para o grupo nem para a assinatura, e os dois budgets marcavam R$ 0,00 em BRL ([evidencias/05-custos-20261129-1416.txt](evidencias/05-custos-20261129-1416.txt)). É o atraso normal do dado de custo; o número medido entra aqui quando aparecer. A conta completa, os outros medidores e a comparação entre os tipos de assinatura estão em [docs/custos.md](docs/custos.md).

Um detalhe que eu não conhecia: pipeline que passa um mês inteiro sem rodar e sem gatilho é cobrado como "inativo", R$ 4,30 por mês. É pouco, mas é exatamente o tipo de custo que aparece quando um ambiente de laboratório fica esquecido.

## Insights

Venho de almoxarifado e MRP na indústria automotiva, com SAP S/4HANA, e muito do que fiz aqui tem equivalente direto nesse mundo.

O budget com alerta é controle orçamentário. É o mesmo raciocínio de acompanhar o consumo de uma verba de manutenção contra o planejado do mês: o alerta de 80% é o momento de conversar, não o de 100%. E o alerta "previsto" é o mais valioso, porque olha a tendência, como uma projeção de consumo que avisa antes de faltar.

A tag é o centro de custo. Sem centro de custo, uma saída de material vira gasto sem dono no razão. Sem tag, um recurso no Azure vira uma linha na fatura que ninguém sabe explicar. Colocar `centro-de-custo` e `projeto` em tudo desde o primeiro recurso custa nada e evita a reconciliação manual depois.

IaC é padronização de processo. Um template ARM é uma instrução de trabalho: qualquer pessoa executa e o resultado sai igual. Criar recurso clicando no portal é como fazer setup de máquina de cabeça; funciona, mas não se repete com garantia.

E o crédito da avaliação é uma verba aprovada com prazo de validade: R$ 1.075 para gastar em 30 dias. Gastar sem controle não gera dívida, mas esvazia a verba antes da hora, e o desafio do Databricks fica sem orçamento. Já o upgrade para Pay-As-You-Go sem budget seria uma compra sem pedido aprovado: o recurso entra, o consumo acontece e a cobrança chega depois. Numa empresa ninguém aceitaria isso sem alçada e sem controle, e na minha conta pessoal também não. Por isso o budget veio antes do Data Factory, e a limpeza tem data marcada na própria tag.

## Possibilidades

Esse ambiente prepara os próximos desafios. Com o Data Factory e os nomes já reservados, o passo natural é criar um Data Lake (Storage Gen2) para receber dados, um workspace Databricks para transformar e um Key Vault para guardar as credenciais. Quero usar dados com cara de supply chain: posição de estoque, consumo por centro de custo, lead time de fornecedor, algo próximo do que eu via no MRP.

Os cuidados de custo vão aumentar bastante. Storage cobra pela capacidade armazenada mesmo sem uso, além das transações. Databricks cobra DBU mais a VM do cluster, e um cluster esquecido ligado é o maior risco da série: queima o crédito em dias. Vou precisar de auto-terminate curto, cluster de um nó e checar preço em Brazil South antes de criar (o ADR-001 já registra isso).

O prazo da avaliação também entra no planejamento. São 30 dias a partir da criação da conta; o que não couber nessa janela vai exigir uma decisão consciente, com o Azure for Students (se a validação sair) ou com o upgrade para Pay-As-You-Go. No segundo caso, o limite de gastos some e o budget da assinatura, hoje uma boa prática, passa a ser a única proteção. Ele fica configurado desde já, como teto de R$ 25 por mês, e cada desafio ganha o seu budget de grupo.

## Como reproduzir e como limpar

Pré-requisitos: uma assinatura Azure, o Azure CLI (ou o Cloud Shell, que já tem) e, se for rodar local, Git Bash ou PowerShell. Atenção: isto cria recursos reais e consome crédito (ou gera cobrança, numa conta paga), ainda que de centavos.

```bash
git clone https://github.com/gorc-supply/dio-azure-databricks-01-adf-custos.git
cd dio-azure-databricks-01-adf-custos
bash scripts/cloudshell/01_setup.sh
bash scripts/cloudshell/02_deploy_infra.sh
bash scripts/cloudshell/03_run_pipeline.sh 3
bash scripts/cloudshell/04_monitoring.sh
bash scripts/cloudshell/05_cost_report.sh
```

Os equivalentes em PowerShell e os detalhes de Cloud Shell estão em [scripts/README.md](scripts/README.md). Para limpar, no mesmo dia:

```bash
bash scripts/cloudshell/99_cleanup.sh
```

O script apaga só o grupo de recursos (e com ele o factory, o alerta, o Action Group, o dashboard e o budget do grupo), confirma com `az group exists` e mantém o budget da assinatura.

![Lista de grupos de recursos depois da limpeza](images/13-limpeza.png)
*Depois do `99_cleanup`: a lista de grupos de recursos da assinatura ficou vazia. A confirmação que vale é a do script, `az group exists` retornando `false`, junto com a leitura do budget `budget-dio-dbx-sub-glb-000` (R$ 25), que continua ativo ([evidencias/99-limpeza.txt](evidencias/99-limpeza.txt)). Como a listagem de grupos da assinatura demorou a refletir mudanças neste dia, eu não uso a lista vazia sozinha como prova.*

## Referências

A lista completa, com as páginas do Microsoft Learn usadas para cada versão de API, comando e preço, está em [docs/referencias.md](docs/referencias.md). As decisões que tomei pelo caminho estão em [docs/decisions/](docs/decisions/).

---

Gabriel Cunha · [github.com/gorc-supply](https://github.com/gorc-supply)
