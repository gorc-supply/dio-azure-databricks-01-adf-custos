#!/usr/bin/env bash
# 03_run_pipeline: dispara o pipeline pl_demo_wait N vezes (padrão 3, máximo 5) e espera cada execução terminar.
# Custo: cada execução = 2 execuções de atividade (Wait + Set Variable) de orquestração no Azure IR.
# Uso: bash scripts/cloudshell/03_run_pipeline.sh [N]
set -euo pipefail
source "$(dirname "$0")/_common.sh"

N="${1:-${PIPELINE_RUNS:-3}}"
[[ "$N" =~ ^[0-9]+$ ]] && (( N >= 1 && N <= 5 )) || die "N deve ser um inteiro de 1 a 5 (recebido: '$N')."

require_subscription
az datafactory show -g "$RG_NAME" -n "$ADF_NAME" --query name -o tsv >/dev/null \
  || die "Data Factory $ADF_NAME não encontrado. Rode antes o 02_deploy_infra.sh"

declare -a RUN_IDS=()
for i in $(seq 1 "$N"); do
  run_id="$(az datafactory pipeline create-run -g "$RG_NAME" --factory-name "$ADF_NAME" \
            --name "$PIPELINE_NAME" --query runId -o tsv)"
  RUN_IDS+=("$run_id")
  info "Execução $i/$N disparada"
  status="Queued"
  for _ in $(seq 1 40); do   # até ~2 minutos por execução
    status="$(az datafactory pipeline-run show -g "$RG_NAME" --factory-name "$ADF_NAME" \
              --run-id "$run_id" --query status -o tsv)"
    [[ "$status" =~ ^(Succeeded|Failed|Cancelled)$ ]] && break
    sleep 3
  done
  [[ "$status" == "Succeeded" ]] && ok "Execução $i: $status" || warn "Execução $i: $status"
done

# Resumo com os IDs de execução trocados por rótulos (run-1, run-2...)
{
  printf '%-6s %-10s %-22s %-22s %s\n' "run" "status" "inicio (UTC)" "fim (UTC)" "duracao_ms"
  for idx in "${!RUN_IDS[@]}"; do
    az datafactory pipeline-run show -g "$RG_NAME" --factory-name "$ADF_NAME" --run-id "${RUN_IDS[$idx]}" \
      --query '[[status, runStart, runEnd, durationInMs]]' -o tsv \
      | awk -v r="run-$((idx + 1))" -F'\t' '{printf "%-6s %-10s %-22s %-22s %s\n", r, $1, substr($2,1,19), substr($3,1,19), $4}'
  done
  echo
  echo "Pipeline: $PIPELINE_NAME | Factory: $ADF_NAME | Grupo: $RG_NAME"
  echo "Execuções de atividade de orquestração geradas: $((N * 2)) (Wait + Set Variable por execução)"
} | tee /dev/stderr | save_evidence "03-execucoes-pipeline.txt"

ok "Pronto. As métricas aparecem no portal em poucos minutos. Próximo: bash scripts/cloudshell/04_monitoring.sh"
