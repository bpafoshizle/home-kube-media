#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${SCRIPT_DIR}/../../helm/charts/radarr"

helm upgrade --install radarr "${CHART_DIR}" \
    --values "${SCRIPT_DIR}/media.radarr.values.yml" \
    --namespace media \
    --create-namespace
