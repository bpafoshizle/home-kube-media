# home-kube-media

Helm charts, values, and deployment scripts for the home Kubernetes media stack (`media` namespace).

## Architecture

| App | Upstream Image | Helm Chart | Persistent SubPaths (`media-lynott` PVC) |
| :--- | :--- | :--- | :--- |
| **Prowlarr** | `lscr.io/linuxserver/prowlarr:latest` | `helm/charts/prowlarr` | `configs/prowlarr` |
| **Radarr** | `lscr.io/linuxserver/radarr:latest` | `helm/charts/radarr` | `configs/radarr`, `downloads/transmission`, `library/movies` |
| **Sonarr** | `lscr.io/linuxserver/sonarr:latest` | `helm/charts/sonarr` | `configs/sonarr`, `downloads/transmission`, `library/tv` |
| **Transmission OpenVPN** | `haugene/transmission-openvpn:latest` | `utkuozdemir/transmission-openvpn` | `downloads/transmission` |

### Key Decisions
- **Direct official images (no custom GHCR middleman)**: Prowlarr, Radarr, and Sonarr pull official multi-arch (`amd64`/`arm64`) images directly from `lscr.io/linuxserver/*:latest` with `pullPolicy: Always`. The legacy 1-line `docker/` wrapper images, GitHub Actions image build workflows, and private `ghcr-docker-home-kube-media` `imagePullSecret` were removed on 2026-12-27 so pods always stay current without manual image rebuilds.
- **Jackett retired**: Superseded by Prowlarr (uninstalled 2026-12-26).
- **HTTPS Ingress via Tailscale**: External access is managed in [`home-kube-setup/kube/media/media-ingress.yaml`](https://github.com/bpafoshizle/home-kube-setup/blob/main/kube/media/media-ingress.yaml) (`https://homelab-media.tail55ae3f.ts.net/{transmission,sonarr,radarr,prowlarr}`). Legacy `ingress-nginx` was retired on 2026-12-26.
- **In-Cluster App-to-App DNS**: App settings stored in SQLite (Prowlarr Applications, synced indexers, and Transmission download clients) use in-cluster Kubernetes Service DNS instead of external Ingress hostnames:
  - Prowlarr: `http://prowlarr/prowlarr`
  - Radarr: `http://radarr/radarr`
  - Sonarr: `http://sonarr/sonarr`
  - Transmission: host `transmission-transmission-openvpn`, port `80`, URL base `/transmission/`
- **Storage**: Uses a single shared `managed-nfs-storage` PVC (`media-lynott`) dynamically provisioned on Synology NAS (`lynott`).

## Deploy / Upgrade

### Full Stack Deploy
```bash
./deploy/06-01-deploy-media.sh
```

### Deploy or Update Individual Apps
```bash
./kube/media/03-install-sonarr.sh
./kube/media/04-install-radarr.sh
./kube/media/05-install-prowlarr.sh
./kube/media/00-install-transmission-openvpn.sh
```

### Pull Latest Upstream App Releases
Because all four workloads use `:latest` with `pullPolicy: Always`, upgrading to the latest upstream release is just a rollout restart:
```bash
kubectl rollout restart deploy/prowlarr deploy/radarr deploy/sonarr deploy/transmission-transmission-openvpn -n media
```

## Repackaging the Helm Chart Repo (GitHub Pages)
Only needed if chart templates under `helm/charts/` change:
```bash
helm package helm/charts/radarr
helm package helm/charts/sonarr
helm package helm/charts/prowlarr
helm repo index --url https://bpafoshizle.github.io/home-kube-media .
```
