# Module 09: CI/CD Integration

| | |
|---|---|
| **Time** | 4 hours |
| **Difficulty** | Advanced |
| **Prerequisites** | Module 08 completed |

---

## 🎯 Learning Objectives

- Integrate Ansible into GitHub Actions workflows
- Use ansible-lint for code quality
- Understand AWX/Ansible Tower for enterprise automation
- Build a complete deployment pipeline: lint → test → deploy
- Implement approval gates and notifications

---

## 🔬 Hands-On Lab

### Exercise 1: Ansible Lint

```bash
# Install ansible-lint (already on control node)
pip3 install ansible-lint

# Lint your playbooks
ansible-lint ~/playbooks/site.yml

# Create a custom lint config
cat > ~/.ansible-lint << 'EOF'
---
skip_list:
  - yaml[line-length]
  - name[missing]
warn_list:
  - experimental
EOF
```

### Exercise 2: GitHub Actions Workflow

Create `.github/workflows/ansible-deploy.yml`:
```yaml
name: Ansible Deployment Pipeline

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  lint:
    name: Lint Ansible Code
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'

      - name: Install dependencies
        run: |
          pip install ansible ansible-lint

      - name: Run ansible-lint
        run: ansible-lint playbooks/

  syntax-check:
    name: Syntax Check
    runs-on: ubuntu-latest
    needs: lint
    steps:
      - uses: actions/checkout@v4

      - name: Install Ansible
        run: pip install ansible

      - name: Syntax check all playbooks
        run: |
          for playbook in playbooks/*.yml; do
            ansible-playbook "$playbook" --syntax-check
          done

  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    needs: syntax-check
    if: github.ref == 'refs/heads/main'
    environment: staging
    steps:
      - uses: actions/checkout@v4

      - name: Install Ansible
        run: pip install ansible boto3

      - name: Deploy to staging
        env:
          ANSIBLE_VAULT_PASSWORD: ${{ secrets.VAULT_PASSWORD }}
        run: |
          echo "$ANSIBLE_VAULT_PASSWORD" > .vault_pass
          ansible-playbook playbooks/site.yml \
            -i inventory/staging \
            --vault-password-file .vault_pass
          rm .vault_pass

  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    needs: deploy-staging
    if: github.ref == 'refs/heads/main'
    environment: production
    steps:
      - uses: actions/checkout@v4

      - name: Install Ansible
        run: pip install ansible boto3

      - name: Deploy to production
        env:
          ANSIBLE_VAULT_PASSWORD: ${{ secrets.VAULT_PASSWORD }}
        run: |
          echo "$ANSIBLE_VAULT_PASSWORD" > .vault_pass
          ansible-playbook playbooks/site.yml \
            -i inventory/production \
            --vault-password-file .vault_pass \
            -e "deployment_type=rolling"
          rm .vault_pass
```

### Exercise 3: AWX/Tower Concepts

AWX is the open-source version of Ansible Tower (Red Hat's enterprise product). It provides:

- **Web UI** for running playbooks
- **Role-Based Access Control** (RBAC)
- **Job scheduling** (cron-like)
- **Inventory syncing** from cloud
- **Credential management** (no vault passwords in CI)
- **Audit logging** (who ran what, when)
- **REST API** for integration

```bash
# Launch AWX using Docker (for learning purposes)
# This requires docker-compose and at least 4GB RAM

# Create AWX docker-compose (simplified)
cat > ~/awx-docker-compose.yml << 'EOF'
version: '3'
services:
  awx-web:
    image: quay.io/awx/awx:latest
    ports:
      - "8080:8052"
    environment:
      - DATABASE_HOST=postgres
      - DATABASE_NAME=awx
      - DATABASE_USER=awx
      - DATABASE_PASSWORD=awxpass
  postgres:
    image: postgres:13
    environment:
      - POSTGRES_DB=awx
      - POSTGRES_USER=awx
      - POSTGRES_PASSWORD=awxpass
EOF
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You can lint Ansible code and fix violations
- [ ] You've created a GitHub Actions deployment pipeline
- [ ] You understand AWX/Tower and its role in enterprise automation
- [ ] You can explain CI/CD for Ansible to an interviewer
- [ ] Validation script passes

---

**Next: [Module 10: Production Patterns →](../10-production-patterns/)**
