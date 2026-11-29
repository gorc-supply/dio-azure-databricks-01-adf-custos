# Verificação dos prints

Capturados em 29/11/2026 por `tools/screenshots/capture.py` (Chromium do Playwright, viewport 1600×900, `pt-BR`). Cada PNG passou por duas checagens:

1. **Visual:** abri e olhei cada imagem procurando Subscription ID, Tenant ID, IDs de grupo de gerenciamento, GUIDs, e-mail, nome de diretório (`*.onmicrosoft.com`), dado de cartão e a área da conta no canto superior direito.
2. **OCR:** `tools/screenshots/verify.py` roda o Tesseract (`por+eng`, imagem ampliada 2×) e aplica as regex de GUID, e-mail e `*.onmicrosoft.com`, mais o e-mail, o tenant e a parte local do e-mail da conta, mantidos só em memória.

| Print | Captura | Visual | OCR | Observação |
|---|---|---|---|---|
| 01-assinatura.png | 1ª | OK | OK | GUIDs e diretório mascarados; o botão "Atualizar" (upgrade) aparece, não foi clicado |
| 02-grupo-recursos-tags.png | refeito (3ª rodada) | OK | OK | 1ª versão saiu com "Mostrar mais (2)"; a refeita mostra as 7 tags, inclusive `expira-em` |
| 03-adf-visao-geral.png | 1ª | OK | OK | |
| 04-adf-studio-pipeline.png | 1ª | OK | OK | |
| 05-adf-execucoes.png | 1ª | OK | OK | 3 execuções `Succeeded` |
| 06-metricas.png | 1ª | OK | OK | aviso de crédito restante visível (informativo) |
| 07-alerta.png | 1ª | OK | OK | |
| 08-budget.png | 1ª | OK | OK | escopo do budget da assinatura aparece como GUID mascarado |
| 09-analise-custos.png | refeito (2ª rodada) | OK | OK | portal mostrou "Não é possível carregar" nas duas capturas |
| 10-dashboard.png | 1ª | OK | OK | |
| 11-arm-template.png | 1ª | OK | OK | |
| 12-cloud-shell.png | refeito (3ª rodada) | OK | **falso positivo** | o OCR leu o `0` de `…-01-adf-custos.git` (no `git clone`) como arroba, e o trecho casou com a regex de e-mail; na imagem não há e-mail. 1ª versão parou no painel inicial sem terminal e foi descartada |
| 13-limpeza.png | 1ª (após o `99_cleanup`) | OK | OK | lista vazia; diretório mascarado; budget da assinatura confirmado por evidência em texto |

Máscaras aplicadas antes de cada screenshot: substituição de texto no DOM de **todos os frames** (o portal usa iframes React) e um retângulo opaco "conta ocultada" sobre a área da conta.

Nada foi criado, alterado ou apagado pelo navegador. O Cloud Shell foi aberto em sessão efêmera ("Não é necessária uma conta de armazenamento"); nenhuma Storage Account foi criada.
