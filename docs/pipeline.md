# Pipeline DevSecOps

```mermaid
flowchart LR
  C[Commit / PR] --> S[Gitleaks<br/>secrets]
  C --> B[Build + tests<br/>couverture]
  C --> SA[Semgrep SAST<br/>SARIF -> GitHub Security]
  C --> SC[SCA<br/>npm audit + Trivy FS]
  C --> I[Checkov<br/>Dockerfile, K8s, Actions]
  B --> Q[SonarQube<br/>Quality Gate]
  B --> D[DAST<br/>ZAP baseline + API]
  S & B & SA & SC --> IM[Image distroless<br/>Trivy + SBOM]
  IM --> P[Push GHCR<br/>signature Cosign]
  P & D & I --> K[Déploiement K8s<br/>PSS restricted]
```

| Étape | Outil | Bloquant | Référence |
|---|---|---|---|
| Secrets | Gitleaks | oui | OWASP A07 / CWE-798 |
| SAST | Semgrep, SonarQube | oui (quality gate) | OWASP Top 10 |
| SCA | npm audit, Trivy | oui (HIGH/CRITICAL) | OWASP A06 |
| Conteneur | Trivy image, distroless, non-root | oui | CIS Docker |
| IaC | Checkov | non (rapport) | CIS Kubernetes |
| DAST | OWASP ZAP | non (rapport) | OWASP ASVS |
| Supply chain | SBOM CycloneDX, Cosign keyless | — | SLSA |
| Runtime | PSS restricted, read-only FS, NetworkPolicy | — | NSA/CISA K8s hardening |
