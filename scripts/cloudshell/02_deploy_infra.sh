#!/usr/bin/env bash
# 02_deploy_infra: cria o grupo de recursos com tags e implanta o Data Factory + pipeline (azuredeploy.json).
# Valida (validate + what-if) antes de criar. Idempotente: rodar de novo não duplica nada.
# Uso: bash scripts/cloudshell/02_deploy_infra.sh
set -euo pipefail
source "$(dirname "$0")/_common.sh"

require_subscription

info "Grupo de recursos: $RG_NAME ($LOCATION) | expira-em=$TAG_EXPIRA_EM"
# shellcheck disable=SC2046
az group create --name "$RG_NAME" --location "$LOCATION" --tags $(tags_cli azure-cli) \
  --query '{name:name, location:location, state:properties.provisioningState, tags:tags}' -o json \
  | save_evidence "02-grupo-recursos.json"

# Arquivo de parâmetros local (ignorado pelo Git)
PARAMS="$ARM_DIR/azuredeploy.parameters.local.json"
cat >"$PARAMS" <<EOF
{
  "\$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentParameters.json#",
  "contentVersion": "1.0.0.0",
  "parameters": {
    "factoryName": { "value": "$ADF_NAME" },
    "location": { "value": "$LOCATION" },
    "pipelineName": { "value": "$PIPELINE_NAME" },
    "waitSeconds": { "value": 5 },
    "tags": { "value": $(tags_json arm-template) }
  }
}
EOF
ok "Parâmetros locais: infra/arm/azuredeploy.parameters.local.json"

info "Validando template..."
az deployment group validate -g "$RG_NAME" --template-file "$ARM_DIR/azuredeploy.json" \
  --parameters @"$PARAMS" --query 'properties.provisioningState' -o tsv
ok "validate: OK"

info "What-if (o que vai mudar)..."
AZURE_CORE_NO_COLOR=true az deployment group what-if -g "$RG_NAME" \
  --template-file "$ARM_DIR/azuredeploy.json" --parameters @"$PARAMS" 2>&1 \
  | tee /dev/stderr | save_evidence "02-what-if.txt"

DEPLOY_NAME="adf-$(date -u +%Y%m%d%H%M%S)"
info "Implantando ($DEPLOY_NAME)..."
az deployment group create -g "$RG_NAME" --name "$DEPLOY_NAME" \
  --template-file "$ARM_DIR/azuredeploy.json" --parameters @"$PARAMS" \
  --query '{deployment:name, state:properties.provisioningState, duration:properties.duration, outputs:properties.outputs}' -o json \
  | save_evidence "02-deploy-adf.json"

az datafactory show -g "$RG_NAME" -n "$ADF_NAME" \
  --query '{name:name, location:location, state:provisioningState, identity:identity.type, tags:tags}' -o json \
  | save_evidence "02-adf.json"
az datafactory pipeline show -g "$RG_NAME" --factory-name "$ADF_NAME" -n "$PIPELINE_NAME" \
  --query '{name:name, activities:activities[].{name:name, type:type}}' -o json \
  | save_evidence "02-pipeline.json"

ok "Infra implantada. Próximo: bash scripts/cloudshell/03_run_pipeline.sh 3"
