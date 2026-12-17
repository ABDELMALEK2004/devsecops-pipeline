#!/usr/bin/env bash
# Exécute localement les mêmes contrôles que la CI (nécessite Docker).
set -euo pipefail
mkdir -p reports
echo "[1/5] Gitleaks";  docker run --rm -v "$PWD":/repo zricethezav/gitleaks:latest detect -s /repo --no-banner || true
echo "[2/5] Semgrep";   docker run --rm -v "$PWD":/src semgrep/semgrep semgrep scan --config p/owasp-top-ten /src | tee reports/semgrep.txt
echo "[3/5] Trivy FS";  docker run --rm -v "$PWD":/src aquasec/trivy fs --scanners vuln,misconfig,secret /src | tee reports/trivy-fs.txt
echo "[4/5] Image";     docker build -t secure-notes-api:local . && docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy image secure-notes-api:local | tee reports/trivy-image.txt
echo "[5/5] ZAP";       docker rm -f notes-local >/dev/null 2>&1 || true
docker run -d --name notes-local -p 3000:3000 -e API_TOKEN=local-token secure-notes-api:local
sleep 4
docker run --rm --network host -v "$PWD/reports":/zap/wrk ghcr.io/zaproxy/zaproxy:stable zap-baseline.py -t http://localhost:3000 -r zap.html || true
docker rm -f notes-local
echo "Rapports dans ./reports"
