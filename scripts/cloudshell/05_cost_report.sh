#!/usr/bin/env bash
# 05_cost_report: consulta o custo do mês (grupo e assinatura) via Cost Management Query API,
# lista os budgets e exporta o template do grupo para infra/exported/. Tudo sanitizado.
# ATENÇÃO: os dados de custo chegam com atraso (em geral 8 a 24 horas). Custo zerado logo
# depois do deploy é esperado. Rode de novo no dia seguinte para ver o número real.
# Uso: bash scripts/cloudshell/05_cost_report.sh
set -euo pipefail
source "$(dirname "$0")/_common.sh"

require_subscription

RG_SCOPE="/subscriptions/$SUB_ID/resourceGroups/$RG_NAME"
SUB_SCOPE="/subscriptions/$SUB_ID"
API="2025-03-01"
BODY='{"type":"ActualCost","timeframe":"MonthToDate","dataset":{"granularity":"None","aggregation":{"totalCost":{"name":"Cost","function":"Sum"}},"grouping":[{"type":"Dimension","name":"ServiceName"}]}}'

cost_query() { # <escopo> -> linhas "servico<TAB>custo<TAB>moeda"
  az rest --method post --url "https://management.azure.com$1/providers/Microsoft.CostManagement/query?api-version=$API" \
    --body "$BODY" --query 'properties.rows[]' -o tsv 2>/dev/null \
    | awk -F'\t' '{printf "  %-35s %12.4f %s\n", $2, $1, $3}'
}

{
  echo "Relatório de custo (ActualCost, mês corrente até hoje)"
  echo "Gerado em: $(date -u +%FT%TZ)"
  echo "Observação: Cost Management atualiza com atraso de várias horas; zero logo após o deploy é esperado."
  echo
  echo "== Grupo de recursos $RG_NAME =="
  out="$(cost_query "$RG_SCOPE" || true)"; echo "${out:-  (sem linhas de custo ainda)}"
  echo
  echo "== Assinatura =="
  out="$(cost_query "$SUB_SCOPE" || true)"; echo "${out:-  (sem linhas de custo ainda)}"
  echo
  echo "== Budgets =="
  for scope_name in "$RG_SCOPE|$BUDGET_RG_NAME" "$SUB_SCOPE|$BUDGET_SUB_NAME"; do
    az rest --method get \
      --url "https://management.azure.com${scope_name%%|*}/providers/Microsoft.Consumption/budgets/${scope_name##*|}?api-version=2024-08-01" \
      --query '[[name, properties.amount, properties.currentSpend.amount, properties.currentSpend.unit]]' -o tsv 2>/dev/null \
      | awk -F'\t' '{printf "  %-30s limite=%s gasto_atual=%s %s\n", $1, $2, $3, $4}' || echo "  ${scope_name##*|}: não encontrado"
  done
} | tee /dev/stderr | save_evidence "05-custos-$(date -u +%Y%m%d-%H%M).txt"

# Export do template do grupo (para comparar com o template autoral)
EXPORT_DIR="$REPO_ROOT/infra/exported"
mkdir -p "$EXPORT_DIR"
info "Exportando template do grupo (az group export)..."
# Grava num temporário e só substitui o arquivo final se o export der certo.
EXPORT_TMP="$(mktemp)"
if az group export --name "$RG_NAME" 2>"$EXPORT_TMP.err" | to_utf8 | sanitize >"$EXPORT_TMP" && [[ -s "$EXPORT_TMP" ]]; then
  mv "$EXPORT_TMP" "$EXPORT_DIR/rg-export.json"
  ok "Template exportado (sanitizado): infra/exported/rg-export.json"
  # Avisos do export (recursos que o Azure não consegue exportar) também viram evidência
  [[ -s "$EXPORT_TMP.err" ]] && save_evidence "05-export-avisos.txt" <"$EXPORT_TMP.err"
else
  warn "Falha no export. Tente de novo ou use o portal: Grupo > Exportar modelo."
  rm -f "$EXPORT_TMP"
fi
rm -f "$EXPORT_TMP.err"

ok "Relatório pronto. Revise evidencias/ e infra/exported/ antes do commit (bash scripts/check-secrets.sh)."
