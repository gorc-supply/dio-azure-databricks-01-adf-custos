#!/usr/bin/env bash
# 04_monitoring: Action Group (e-mail), alerta de métrica do ADF, budget do grupo (R$ 10), dashboard
# (monitoring.json, escopo do grupo) e budget PERMANENTE da assinatura (R$ 25, budget-subscription.json).
# O e-mail é lido da conta logada e gravado só nos arquivos *.parameters.local.json (ignorados pelo Git).
# Uso: bash scripts/cloudshell/04_monitoring.sh
set -euo pipefail
source "$(dirname "$0")/_common.sh"

require_subscription
az group show -n "$RG_NAME" --query name -o tsv >/dev/null || die "Grupo $RG_NAME não existe. Rode o 02 antes."

EMAIL="$(alert_email)"
ok "E-mail de alerta lido da conta logada (não será exibido nem versionado)"

RG_SCOPE="/subscriptions/$SUB_ID/resourceGroups/$RG_NAME"
SUB_SCOPE="/subscriptions/$SUB_ID"
RG_START="$(budget_start_date "$RG_SCOPE" "$BUDGET_RG_NAME")"
SUB_START="$(budget_start_date "$SUB_SCOPE" "$BUDGET_SUB_NAME")"
info "startDate dos budgets: grupo=$RG_START | assinatura=$SUB_START"

# ------------------------------------------------------------------ grupo
MON_PARAMS="$ARM_DIR/monitoring.parameters.local.json"
cat >"$MON_PARAMS" <<EOF
{
  "\$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "factoryName": { "value": "$ADF_NAME" },
    "alertEmail": { "value": "$EMAIL" },
    "actionGroupName": { "value": "$AG_NAME" },
    "actionGroupShortName": { "value": "$AG_SHORT" },
    "alertName": { "value": "$ALERT_NAME" },
    "dashboardName": { "value": "$DASH_NAME" },
    "budgetName": { "value": "$BUDGET_RG_NAME" },
    "budgetAmount": { "value": $BUDGET_RG_VALOR },
    "budgetStartDate": { "value": "$RG_START" },
    "tags": { "value": $(tags_json arm-template) }
  }
}
EOF

info "Validando monitoring.json..."
az deployment group validate -g "$RG_NAME" --template-file "$ARM_DIR/monitoring.json" \
  --parameters @"$MON_PARAMS" --query 'properties.provisioningState' -o tsv
AZURE_CORE_NO_COLOR=true az deployment group what-if -g "$RG_NAME" \
  --template-file "$ARM_DIR/monitoring.json" --parameters @"$MON_PARAMS" 2>&1 \
  | tee /dev/stderr | save_evidence "04-what-if-monitoring.txt"

info "Implantando monitoramento do grupo..."
az deployment group create -g "$RG_NAME" --name "monitoring-$(date -u +%Y%m%d%H%M%S)" \
  --template-file "$ARM_DIR/monitoring.json" --parameters @"$MON_PARAMS" \
  --query '{deployment:name, state:properties.provisioningState, outputs:properties.outputs}' -o json \
  | save_evidence "04-deploy-monitoring.json"

# ------------------------------------------------------------------ assinatura
SUB_PARAMS="$ARM_DIR/budget-subscription.parameters.local.json"
cat >"$SUB_PARAMS" <<EOF
{
  "\$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "budgetName": { "value": "$BUDGET_SUB_NAME" },
    "amount": { "value": $BUDGET_SUB_VALOR },
    "startDate": { "value": "$SUB_START" },
    "contactEmails": { "value": [ "$EMAIL" ] },
    "locale": { "value": "pt-br" }
  }
}
EOF

info "Validando budget-subscription.json (escopo de assinatura)..."
az deployment sub validate --location "$LOCATION" --template-file "$ARM_DIR/budget-subscription.json" \
  --parameters @"$SUB_PARAMS" --query 'properties.provisioningState' -o tsv
AZURE_CORE_NO_COLOR=true az deployment sub what-if --location "$LOCATION" \
  --template-file "$ARM_DIR/budget-subscription.json" --parameters @"$SUB_PARAMS" 2>&1 \
  | tee /dev/stderr | save_evidence "04-what-if-budget-sub.txt"

info "Implantando budget permanente da assinatura..."
az deployment sub create --location "$LOCATION" --name "budget-sub-$(date -u +%Y%m%d%H%M%S)" \
  --template-file "$ARM_DIR/budget-subscription.json" --parameters @"$SUB_PARAMS" \
  --query '{deployment:name, state:properties.provisioningState}' -o json \
  | save_evidence "04-deploy-budget-sub.json"

# ------------------------------------------------------------------ conferência
{
  echo "== Recursos no grupo =="
  az resource list -g "$RG_NAME" --query '[].{nome:name, tipo:type, local:location}' -o table
  echo
  echo "== Alerta =="
  az monitor metrics alert show -g "$RG_NAME" -n "$ALERT_NAME" \
    --query '{nome:name, ativo:enabled, severidade:severity, janela:windowSize, criterio:criteria.allOf[0].metricName, operador:criteria.allOf[0].operator, limite:criteria.allOf[0].threshold}' -o json
  echo
  echo "== Budgets =="
  for scope_name in "$RG_SCOPE|$BUDGET_RG_NAME" "$SUB_SCOPE|$BUDGET_SUB_NAME"; do
    az rest --method get \
      --url "https://management.azure.com${scope_name%%|*}/providers/Microsoft.Consumption/budgets/${scope_name##*|}?api-version=2024-08-01" \
      --query '{nome:name, valor:properties.amount, periodo:properties.timeGrain, inicio:properties.timePeriod.startDate, gastoAtual:properties.currentSpend, limites:properties.notifications.*.threshold}' -o json \
      || echo "  ${scope_name##*|}: não encontrado (o budget pode levar alguns minutos para aparecer)"
  done
} | tee /dev/stderr | save_evidence "04-monitoramento.txt"

ok "Monitoramento pronto. Próximo: bash scripts/cloudshell/05_cost_report.sh"
