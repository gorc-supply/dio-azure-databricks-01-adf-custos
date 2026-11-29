#!/usr/bin/env bash
# 01_setup: confere a assinatura, registra os providers necessários e instala a extensão datafactory.
# Não cria recurso nenhum e não gera custo. Idempotente.
# Uso: bash scripts/cloudshell/01_setup.sh
set -euo pipefail
source "$(dirname "$0")/_common.sh"

require_subscription

# Providers usados no desafio (Microsoft.CloudShell é exigido pela sessão efêmera do Cloud Shell). Registrar é gratuito.
PROVIDERS=(Microsoft.DataFactory Microsoft.Insights Microsoft.AlertsManagement Microsoft.Consumption Microsoft.CostManagement Microsoft.Portal Microsoft.CloudShell)

info "Verificando providers..."
for p in "${PROVIDERS[@]}"; do
  state="$(az provider show --namespace "$p" --query registrationState -o tsv 2>/dev/null || echo NotRegistered)"
  if [[ "$state" == "Registered" ]]; then
    ok "$p: Registered"
  else
    info "$p: $state -> registrando (pode levar alguns minutos)"
    az provider register --namespace "$p" --wait --only-show-errors
    ok "$p: Registered"
  fi
done

# Extensão do Azure CLI para comandos `az datafactory ...`
if az extension show --name datafactory >/dev/null 2>&1; then
  ok "Extensão datafactory já instalada ($(az extension show --name datafactory --query version -o tsv))"
else
  info "Instalando extensão datafactory..."
  az extension add --name datafactory --only-show-errors
  ok "Extensão datafactory instalada"
fi

# Moeda de cobrança: a API de consulta de custos devolve a coluna Currency
info "Consultando moeda de cobrança via Cost Management..."
currency="$(az rest --method post \
  --url "https://management.azure.com/subscriptions/$SUB_ID/providers/Microsoft.CostManagement/query?api-version=2025-03-01" \
  --body '{"type":"ActualCost","timeframe":"MonthToDate","dataset":{"granularity":"None","aggregation":{"totalCost":{"name":"Cost","function":"Sum"}}}}' \
  --query 'properties.rows[0][1]' -o tsv 2>/dev/null || true)"
[[ -n "$currency" ]] && ok "Moeda de cobrança: $currency" || warn "Sem linhas de custo no mês ainda; moeda não retornada (normal em conta sem uso)."

# Evidência sanitizada
{
  echo "Assinatura: $SUB_NAME"
  echo "Estado: $SUB_STATE"
  echo "Subscription ID: $SUB_ID"
  echo "Tenant ID: $TENANT_ID"
  echo "Usuário: $AZ_USER"
  echo "Moeda (Cost Management): ${currency:-indisponível}"
  echo
  echo "Providers:"
  for p in "${PROVIDERS[@]}"; do
    printf '  %-28s %s\n' "$p" "$(az provider show --namespace "$p" --query registrationState -o tsv)"
  done
  echo
  echo "Azure CLI: $(az version --query '"azure-cli"' -o tsv)"
  echo "Extensão datafactory: $(az extension show --name datafactory --query version -o tsv)"
} | save_evidence "01-setup.txt"

ok "Setup concluído. Próximo: bash scripts/cloudshell/02_deploy_infra.sh"
