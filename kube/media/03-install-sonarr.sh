#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHART_DIR="${SCRIPT_DIR}/../../helm/charts/sonarr"

helm upgrade --install sonarr "${CHART_DIR}" \
    --values "${SCRIPT_DIR}/media.sonarr.values.yml" \
    --namespace media \
    --create-namespace
