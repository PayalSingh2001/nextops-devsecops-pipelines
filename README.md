# NextOps Industrial Software — DevSecOps Multi-Stage CI/CD Pipelines

[![Azure Pipelines](https://img.shields.io/badge/CI%2FCD-Azure_Pipelines-0078D4?style=for-the-badge&logo=azuredevops&logoColor=white)](azure-pipelines/nextops-master-orchestrator.yml)
[![GitHub Actions](https://img.shields.io/badge/Automation-GitHub_Actions-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](workflows/github-actions-ci-cd.yml)
[![DevSecOps](https://img.shields.io/badge/Security-Checkov_%2B_Trivy-22C55E?style=for-the-badge)](#pipeline-stages)
[![License: MIT](https://img.shields.io/badge/License-MIT-A78BFA?style=for-the-badge)](LICENSE)

Reusable multi-stage DevSecOps YAML pipeline templates and helper automation scripts orchestrating the **3-Stage Ordered Deployment** across the **4 NextOps Industrial Azure Repos**.

---

## HLD Service & Repository Mapping

| Deployment Order | HLD Deployment Stage | Azure DevOps Source Repository | Target Runtime Tier |
|---|---|---|---|
| **1** | **Database Deployment (Manual + Automation)** | `nextops-database` | `postgresql-vm` |
| **2A** | **Backend Deployment (Manual + Automation)** | `nextops-ingestion-service` | Ingestion Service / Event Hub |
| **2B** | **Backend Deployment (Manual + Automation)** | `nextops-query-service` | `backend-vm1..4` via Internal Load Balancer (`Python / Java / .NET / Go / Rust`) |
| **3** | **Frontend Deployment (Manual + Automation)** | `nextops-dashboard` | `frontend-vm1..4` via Frontend Load Balancer |

---

## Pipeline Stages Architecture

```mermaid
flowchart LR
    S1["Stage 1: Validate"] --> S2["Stage 2: Security Scan"]
    S2 --> S3["Stage 3: Cost Estimation"]
    S3 --> S4["Stage 4: Ordered Apply (DB -> Backend -> Frontend)"]
    S4 --> S5["Stage 5: Drift Detection"]
```

### Ordered 3-Tier Deployment Sequence

```mermaid
sequenceDiagram
    participant Pipeline as NextOps Orchestrator
    participant DB as 1. Database (postgresql-vm)
    participant BE as 2. Backend (Event Hub + backend-vm1..4)
    participant FE as 3. Frontend (frontend-vm1..4)

    Pipeline->>DB: Validate + Security Scan + Schema Apply
    DB-->>Pipeline: PostgreSQL Ready
    Pipeline->>BE: Deploy Ingestion Service & Data Query Service
    BE-->>Pipeline: Internal LB Endpoint Verified
    Pipeline->>FE: Bind Backend Endpoint & Deploy Dashboard
    FE-->>Pipeline: Smoke Check & Drift Report Complete
```

---

## Repository Structure

```text
nextops-devsecops-pipelines/
├── .gitignore
├── LICENSE
├── README.md
├── workflows/
│   └── github-actions-ci-cd.yml
├── azure-pipelines/
│   ├── nextops-master-orchestrator.yml
│   └── templates/
│       ├── stage-validate.yml
│       ├── stage-security-scan.yml
│       ├── stage-cost-estimation.yml
│       ├── stage-apply.yml
│       └── stage-drift-detection.yml
└── scripts/
    ├── validate-deployment-order.sh
    ├── check-service-endpoints.py
    └── drift-report.ps1
```

---

## Quick Start

```bash
# Validate deployment order manifest before pipeline execution
bash scripts/validate-deployment-order.sh

# Verify Backend Internal Load Balancer & Sensor URL endpoints
python3 scripts/check-service-endpoints.py --dry-run

# Run PowerShell drift assessment summary
pwsh -File scripts/drift-report.ps1 -Environment dev
```

---

**Author:** Payal Singh (`payalsinghsmailbox@gmail.com`) | [LinkedIn](https://www.linkedin.com/in/payalsingh-)
