#!/usr/bin/env bash
# Switch the local drug-shortage stack between modes to manage Mac load.
#   ./stack-mode.sh lite    stop background loaders and heavy extras (data is kept)
#   ./stack-mode.sh full    start everything again
#   ./stack-mode.sh status  show containers, memory, swap and Ollama
# Lite keeps: EWS db, gateway, domain services, fda-ingest, RecallSync api+db,
# WarnSync api+db+redis, so the website, chat and verifiers keep working.
set -euo pipefail
cd "$(dirname "$0")"

# Containers stopped in lite mode (data volumes are kept)
LITE_STOP=(
  drug-shortage-ews-api-airflow-1
  drug-shortage-ews-api-mlflow-1
  recallsync-scheduler-1
  recallsync-mcp-1
  warnsync-worker-1
  warnsync-beat-1
)

case "${1:-status}" in
  lite)
    docker stop "${LITE_STOP[@]}"
    echo "Lite mode on. Scheduled loads (Airflow), MLflow, RecallSync/WarnSync workers are stopped."
    echo "Ollama unloads its models by itself after ~5 min idle."
    ;;
  full)
    docker start "${LITE_STOP[@]}"
    echo "Full mode on."
    ;;
  status)
    docker stats --no-stream --format 'table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}'
    echo; sysctl vm.swapusage; uptime
    echo; ~/.local/bin/ollama ps 2>/dev/null || true
    ;;
  *) echo "usage: $0 lite|full|status"; exit 1 ;;
esac
