p04-linux-monitoring-log-automation/
├── argocd/
│   └── applicationset.yaml
├── config/
│   ├── crontab.example
│   └── logrotate.conf
├── docker/
│   └── Dockerfile
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── jenkins_instructions_execution_validation.txt
│   └── jenkins.gitops_instructions_execution_validation.txt
├── k8s/
│   ├── base/
│   │   ├── daemonset-or-deploy.yaml
│   │   ├── kustomization.yaml
│   │   ├── namespace.yaml
│   │   └── service.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/kustomization.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/kustomization.yaml
│       └── prod/kustomization.yaml
├── scripts/
│   ├── autofix.sh
│   ├── log_cleanup.sh
│   ├── system_health.sh
│   └── validate.sh
├── .env
├── .env.example
├── .gitignore
├── .gitignore.example
├── docker-compose.yml
├── Jenkinsfile
├── Jenkinsfile.gitops
└── README.md



==================

# p04-linux-monitoring-log-automation

**SrinuTechGuru Linux Health Monitoring, Log Rotation & Alert Automation** — lightweight, production-grade Bash + Cron + Logrotate + Prometheus `node_exporter` textfile collector stack running on Linux hosts, Docker Compose, and Kubernetes (`cka` KinD / EKS).

## Why This Project
- **Prevents disk exhaustion outages** by compressing logs older than 7 days and purging archives older than 30 days.
- **Zero heavy agents** — pure Bash scripts export custom CPU, RAM, and disk gauges directly to Prometheus via `node_exporter`'s textfile collector.
- **Cross-platform** — runs on macOS (for local testing) and Linux/Alpine containers.

## Architecture
```text
Cron (every 5 min) ──▶ system_health.sh ──▶ alerts/health logs + srinutechguru_health.prom
Cron (daily 02:00) ──▶ log_cleanup.sh   ──▶ gzip >7d logs to archive/, delete >30d .gz
                                              │
                                              ▼
                                node-exporter (:9100/metrics) ──▶ Prometheus (:9090) ──▶ Grafana (:3000)
