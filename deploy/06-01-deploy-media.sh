#!/usr/bin/env bash
# Deploy the media stack (Transmission OpenVPN, Sonarr, Radarr, Prowlarr)
# Ingress is managed via Tailscale in home-kube-setup/kube/media/media-ingress.yaml.
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MEDIA_DIR="${SCRIPT_DIR}/../kube/media"

kubectl apply -f "${MEDIA_DIR}/media.namespace.yml"
kubectl apply -f "${MEDIA_DIR}/media.persistentvolumeclaim.yml"

# Ensure OpenVPN secret exists (requires VPN_USERNAME and VPN_PASSWORD if creating fresh)
if ! kubectl get secret openvpn -n media >/dev/null 2>&1; then
    bash "${MEDIA_DIR}/00-install-openvpn-secret.sh"
fi

bash "${MEDIA_DIR}/00-install-transmission-openvpn.sh"
bash "${MEDIA_DIR}/03-install-sonarr.sh"
bash "${MEDIA_DIR}/04-install-radarr.sh"
bash "${MEDIA_DIR}/05-install-prowlarr.sh"
