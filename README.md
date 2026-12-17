# DevSecOps Pipeline — Secure Notes API

Pipeline CI/CD « shift-left » complet autour d'une API Node.js : détection de secrets, SAST, SCA, scan de conteneur, IaC, DAST, SBOM, signature d'image et déploiement Kubernetes durci.

Auteur : Abdelmalek ELMANSOURI — ENSIASD, Cybersécurité et Confiance Numérique

![devsecops](https://github.com/ABDELMALEK2004/devsecops-pipeline/actions/workflows/devsecops.yml/badge.svg)

## Démarrage rapide
```bash
npm ci && npm test
API_TOKEN=$(openssl rand -hex 24) docker compose up --build        # API sur :3000
docker compose --profile sonar up -d sonarqube                     # SonarQube sur :9000
./scripts/local-scan.sh                                            # tous les scans en local
```

## Pipeline
Détails et schéma : [docs/pipeline.md](docs/pipeline.md). Workflow : `.github/workflows/devsecops.yml` ; alternative : `Jenkinsfile`.

## Configuration GitHub
| Type | Nom | Usage |
|---|---|---|
| Variable | `SONAR_ENABLED=true` | Active le job SonarQube |
| Secret | `SONAR_TOKEN`, `SONAR_HOST_URL` | SonarQube / SonarCloud |
| Variable | `DEPLOY_ENABLED=true` | Active le déploiement |
| Secret | `KUBECONFIG_B64` | `base64 -w0 ~/.kube/config` |
| Secret K8s | `api-token` | `kubectl -n secure-notes create secret generic api-token --from-literal=token=...` |

Sans ces réglages, le pipeline exécute tous les scans et publie l'image sur GHCR ; SonarQube et le déploiement sont ignorés.

## Mesures de sécurité dans l'application
Helmet (CSP, HSTS), limitation de débit, taille de corps limitée, validation d'entrée, jeton comparé à temps constant, image distroless non-root, système de fichiers en lecture seule.

## Licence
MIT
