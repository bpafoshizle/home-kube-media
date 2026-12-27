#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

helm repo add utkuozdemir https://utkuozdemir.org/helm-charts 2>/dev/null || true
helm repo update utkuozdemir

helm upgrade --install transmission utkuozdemir/transmission-openvpn \
    --values "${SCRIPT_DIR}/media.transmission-openvpn.values.yml" \
    --namespace media
