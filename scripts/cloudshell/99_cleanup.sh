#!/usr/bin/env bash
# 99_cleanup: apaga APENAS o grupo de recursos do desafio (e com ele ADF, pipeline, alerta,
# Action Group, dashboard e budget do grupo). O budget da assinatura (R$ 25) FICA, de propósito.
# NÃO rode antes de tirar os prints. Pede confirmação digitando o nome do grupo (ou use --yes).
# Uso: bash scripts/cloudshell/99_cleanup.sh [--yes]
set -euo pipefail
source "$(dirname "$0")/_common.sh"

require_subscription

if [[ "$(az group exists -n "$RG_NAME")" != "true" ]]; then
  ok "Grupo $RG_NAME já não existe. Nada a fazer."
  exit 0
fi

info "Recursos que serão apagados junto com $RG_NAME:"
az resource list -g "$RG_NAME" --query '[].{nome:name, tipo:type}' -o table

if [[ "${1:-}" != "--yes" ]]; then
  read -r -p "Digite o nome do grupo para confirmar ($RG_NAME): " answer
  [[ "$answer" == "$RG_NAME" ]] || die "Confirmação não confere. Nada foi apagado."
fi

info "Apagando $RG_NAME (aguardando terminar)..."
az group delete --name "$RG_NAME" --yes

exists="$(az group exists -n "$RG_NAME")"
[[ "$exists" == "false" ]] || die "az group exists ainda retorna '$exists'."

{
  echo "az group exists -n $RG_NAME -> $exists"
  echo
  echo "Grupos de recursos restantes na assinatura:"
  az group list --query '[].{nome:name, local:location}' -o table
  echo
  echo "Budget permanente da assinatura (deve continuar existindo):"
  az rest --method get \
    --url "https://management.azure.com/subscriptions/$SUB_ID/providers/Microsoft.Consumption/budgets/$BUDGET_SUB_NAME?api-version=2024-08-01" \
    --query '{nome:name, valor:properties.amount, periodo:properties.timeGrain}' -o json 2>/dev/null \
    || echo "  (budget $BUDGET_SUB_NAME não encontrado)"
} | tee /dev/stderr | save_evidence "99-limpeza.txt"

ok "Limpeza concluída. O budget da assinatura continua como alarme da série."
