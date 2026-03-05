# 🔧 Ansible Automation: Zero to Hero

![Difficulty](https://img.shields.io/badge/Difficulty-Beginner%20to%20Advanced-blue)
![Modules](https://img.shields.io/badge/Modules-10%20%2B%20Capstone-green)
![Time](https://img.shields.io/badge/Estimated%20Time-40%20Hours-orange)
![Hands--On](https://img.shields.io/badge/100%25-Hands--On-red)

**Master Ansible from installation to production-grade automation. Build a portfolio-ready project that proves your configuration management skills to hiring managers.**

---

## 📋 Table of Contents

- [What You'll Learn](#what-youll-learn)
- [Architecture Overview](#architecture-overview)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Learning Path](#learning-path)
- [How Validation Works](#how-validation-works)
- [Capstone Project](#capstone-project)
- [Portfolio Showcase](#portfolio-showcase)
- [Troubleshooting](#troubleshooting)

---

## 🎯 What You'll Learn

By completing this project, you will be able to:

- **Install and configure** Ansible on any operating system
- **Write inventories** (static and dynamic) to manage hundreds of servers
- **Run ad-hoc commands** to quickly manage remote systems
- **Create playbooks** with variables, conditionals, loops, handlers, and error handling
- **Build reusable roles** and publish them to Ansible Galaxy
- **Use Jinja2 templates** to generate dynamic configuration files
- **Manage secrets** with Ansible Vault (encrypt passwords, API keys, certificates)
- **Use dynamic inventory** with AWS, Azure, and GCP
- **Integrate Ansible with CI/CD** pipelines (GitHub Actions, Jenkins, AWX)
- **Apply production patterns**: rolling updates, canary deploys, idempotent operations
- **Deploy a complete multi-tier application** as your capstone project

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    YOUR LAPTOP / WORKSTATION                 │
│                                                             │
│  ┌──────────────────────────────────────────────────────┐   │
│  │              Docker Compose Lab Environment           │   │
│  │                                                      │   │
│  │  ┌─────────────┐                                     │   │
│  │  │  Control     │── SSH ──┐                          │   │
│  │  │  Node        │         │                          │   │
│  │  │  (Ansible)   │         ▼                          │   │
│  │  └─────────────┘   ┌─────────────┐                  │   │
│  │                    │  web-node-1  │ (Ubuntu 22.04)   │   │
│  │                    │  Nginx + App │                   │   │
│  │                    └─────────────┘                    │   │
│  │                         │                             │   │
│  │                    ┌─────────────┐                    │   │
│  │                    │  web-node-2  │ (Ubuntu 22.04)    │   │
│  │                    │  Nginx + App │                   │   │
│  │                    └─────────────┘                    │   │
│  │                         │                             │   │
│  │                    ┌─────────────┐                    │   │
│  │                    │  db-node-1   │ (CentOS 9)       │   │
│  │                    │  PostgreSQL  │                   │   │
│  │                    └─────────────┘                    │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

The entire lab runs on your machine using Docker. No cloud account needed!

---

## ✅ Prerequisites

| Requirement | Why You Need It | How to Check |
|---|---|---|
| **Docker Desktop** | Runs the lab environment | `docker --version` |
| **Docker Compose** | Orchestrates multiple containers | `docker compose version` |
| **Git** | Clone this repo and track your work | `git --version` |
| **Text Editor** | Write YAML files (VS Code recommended) | - |
| **Terminal** | Run commands (bash, zsh, PowerShell) | - |
| **4GB+ RAM free** | For running 4 containers | - |

> **No prior Ansible experience needed!** We start from absolute zero.

---

## 🚀 Quick Start

```bash
# 1. Clone this repository
git clone https://github.com/techlearn-center/ansible-automation.git
cd ansible-automation

# 2. Start the lab environment (4 containers)
docker compose up -d

# 3. Verify all containers are running
docker compose ps

# 4. Connect to the Ansible control node
docker exec -it control-node bash

# 5. Verify Ansible is working
ansible --version

# 6. Test connectivity to all managed nodes
ansible all -m ping

# You should see SUCCESS for all 3 nodes. You're ready to learn!
```

---

## 📚 Learning Path

Complete each module in order. Each builds on the previous one.

| # | Module | What You'll Build | Time |
|---|---|---|---|
| 01 | [Introduction & Setup](modules/01-introduction-and-setup/) | Working Ansible lab environment | 2 hrs |
| 02 | [Inventory & Configuration](modules/02-inventory-and-configuration/) | Multi-group inventory with variables | 3 hrs |
| 03 | [Ad-Hoc Commands](modules/03-ad-hoc-commands/) | System management one-liners | 2 hrs |
| 04 | [Playbook Fundamentals](modules/04-playbook-fundamentals/) | Complete web server playbook | 5 hrs |
| 05 | [Roles & Galaxy](modules/05-roles-and-galaxy/) | Reusable Nginx and PostgreSQL roles | 4 hrs |
| 06 | [Templates & Files](modules/06-templates-and-files/) | Dynamic config generation system | 3 hrs |
| 07 | [Vault & Secrets](modules/07-vault-and-secrets/) | Encrypted secrets management | 3 hrs |
| 08 | [Dynamic Inventory & Cloud](modules/08-dynamic-inventory-and-cloud/) | AWS/Azure inventory plugins | 4 hrs |
| 09 | [CI/CD Integration](modules/09-ci-cd-integration/) | Automated deployment pipeline | 4 hrs |
| 10 | [Production Patterns](modules/10-production-patterns/) | Rolling updates and canary deploys | 5 hrs |
| 🏆 | [Capstone Project](capstone/) | Full multi-tier app deployment | 5 hrs |

**Total: ~40 hours to mass mastery**

---

## ✔️ How Validation Works

Every module has a `validation/validate.sh` script that checks your work:

```bash
# Validate a specific module
bash modules/01-introduction-and-setup/validation/validate.sh

# Validate ALL modules at once
bash scripts/validate-all.sh
```

Each validation script will output:
```
[PASS] ✅ Ansible is installed (version 2.15+)
[PASS] ✅ Inventory file exists with correct groups
[FAIL] ❌ SSH connectivity to web-node-1 failed
       💡 Hint: Check that your SSH key is copied. Run: ssh-copy-id user@web-node-1
```

**Your goal: Get all PASS on every module!**

---

## 🏆 Capstone Project

After completing all 10 modules, you'll tackle the capstone:

**Deploy a Complete E-Commerce Platform:**
- Load balancer (HAProxy) across 2 web servers
- Application servers running a Python Flask app
- PostgreSQL database with automated backups
- Monitoring with Prometheus node exporters
- Centralized logging
- SSL/TLS certificates
- Rolling update deployment strategy
- Automated backup and restore procedures

This capstone alone is a portfolio project that demonstrates production-level Ansible skills.

---

## 💼 Portfolio Showcase

When you complete this project, you can:

1. **Add to your resume**: "Designed and implemented infrastructure automation using Ansible for multi-tier application deployment with rolling updates, vault-encrypted secrets, and CI/CD integration"

2. **Show in interviews**: Run the capstone deployment live during a technical interview

3. **Link on LinkedIn/GitHub**: This repo serves as proof of your Ansible expertise

See [docs/portfolio-guide.md](docs/portfolio-guide.md) for detailed guidance on showcasing this project.

---

## 🔧 Troubleshooting

Having issues? Check [docs/troubleshooting.md](docs/troubleshooting.md) for solutions to common problems.

---

## 📖 Additional Resources

- [docs/interview-questions.md](docs/interview-questions.md) - 50+ Ansible interview questions with detailed answers
- [docs/architecture.md](docs/architecture.md) - Detailed architecture diagrams
- [docs/portfolio-guide.md](docs/portfolio-guide.md) - How to showcase this to hiring managers

---

## 🤝 Contributing

Found a bug or want to improve a module? PRs are welcome!

---

**Ready to start? Head to [Module 01: Introduction & Setup →](modules/01-introduction-and-setup/)**
