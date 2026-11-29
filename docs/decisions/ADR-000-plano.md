# ADR-000 — Diagnóstico inicial e plano de execução

- **Data:** 2026-11-29
- **Status:** aceito

## Diagnóstico (fase 0)

| Item | Resultado |
|---|---|
| `git` | instalado (2.56) |
| `gh auth status` | logado como `gorc-supply`, escopos `repo` e `workflow` |
| `az` (Azure CLI) | **não instalado** nesta máquina (nem no PATH, nem nos caminhos padrão do MSI) |
| `az account show` | impossível rodar → assinatura, `state`, moeda e providers **não verificados por CLI** |
| Moeda de cobrança | R$ (BRL); confirmada depois pelos budgets |
| Tipo de assinatura | registrado aqui como Pay-As-You-Go sem crédito; **corrigido no [ADR-003](ADR-003-tipo-de-assinatura.md)**: é uma avaliação gratuita com crédito e limite de gastos |
| Python local | não instalado (alias da Microsoft Store) |

## Decisão

O prompt manda não travar quando o `az` não estiver disponível. Por isso:

1. **Não instalei o Azure CLI por conta própria.** A instalação via `winget install Microsoft.AzureCLI` pede elevação (UAC) e, mesmo instalada, o `az login` exige interação no navegador com a conta pessoal, que só o Gabriel pode fazer. Instalar e login viram a pendência nº 1 em `PENDENCIAS.md`.
2. Todo o resto foi preparado e validado offline: nomenclatura, templates ARM, scripts Bash e PowerShell, documentação, estimativa de custo com preços oficiais (Azure Retail Prices API) e publicação do repositório.
3. A validação `az deployment ... validate` e `what-if` está embutida nos scripts 02 e 04 e roda **antes** de qualquer criação. Offline, os templates passaram por checagem de JSON e de estrutura (ver `evidencias/validacao-offline.txt`).
4. Fases 4 (execução real) e a parte "exportado" da fase 5 ficam **bloqueadas** até o login. O README deixa claro o que é evidência real e o que é aguardado, sem números inventados.

## Plano

| Fase | O que entrega |
|---|---|
| 0 | este ADR |
| 1 | repo local, `.gitignore`, `.env.example`, pastas, `docs/nomenclatura.md` |
| 2 | `infra/arm/*` validados offline; validação real dentro dos scripts |
| 3 | `scripts/cloudshell/01..05,99` e `scripts/powershell/01..05,99` |
| 4 | **bloqueada**: comandos prontos em `PENDENCIAS.md` |
| 5 | `docs/custos.md` com estimativa; `docs/arm-exportado-vs-autoral.md` com o que esperar e o roteiro de comparação |
| 6 | `README.md`, `images/CHECKLIST-PRINTS.md`, `docs/referencias.md` |
| 7 | repositório público `gorc-supply/dio-azure-databricks-01-adf-custos` com checagem de segredos |
| 8 | `docs/portfolio/` |
| 9 | `PENDENCIAS.md` |

## Consequências

- Nenhum recurso foi criado no Azure nesta sessão. Custo desta sessão: R$ 0,00.
- O Gabriel roda `01` a `05` (≈ 15 min) depois de instalar o CLI e logar. Os scripts gravam as evidências sanitizadas automaticamente.
