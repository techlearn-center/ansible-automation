# 🏆 Capstone Project: Multi-Tier Application Deployment

## Overview

Deploy a complete e-commerce platform with:
- **2 Web Servers** running Nginx as reverse proxy
- **2 Application Servers** running a Python Flask API
- **1 Database Server** running PostgreSQL with automated backups
- **Rolling update** deployment strategy
- **Vault-encrypted** secrets
- **Monitoring** with health checks

This capstone demonstrates production-level Ansible skills.

---

## Requirements

### Architecture
```
                    ┌──────────────┐
                    │ Load Balancer│
                    │   (Nginx)    │
                    └──────┬───────┘
                           │
              ┌────────────┴────────────┐
              │                         │
       ┌──────┴──────┐          ┌──────┴──────┐
       │  Web Node 1 │          │  Web Node 2 │
       │  Nginx +    │          │  Nginx +    │
       │  Flask App  │          │  Flask App  │
       └──────┬──────┘          └──────┬──────┘
              │                         │
              └────────────┬────────────┘
                           │
                    ┌──────┴──────┐
                    │  DB Node 1  │
                    │ PostgreSQL  │
                    │ + Backups   │
                    └─────────────┘
```

### What You Must Implement

1. **Roles**: Create separate roles for nginx, flask_app, and postgresql
2. **Templates**: All config files must use Jinja2 templates
3. **Vault**: Database passwords and API keys must be vault-encrypted
4. **Handlers**: Services must restart only when config changes
5. **Rolling Updates**: Deploy app updates one server at a time
6. **Health Checks**: Verify each server is healthy before proceeding
7. **Backup**: Automated PostgreSQL backup script via cron
8. **Idempotency**: Running the playbook twice should show `changed=0`

### Acceptance Criteria

- [ ] All roles are self-contained and reusable
- [ ] `ansible-playbook capstone/site.yml` deploys the entire stack
- [ ] `ansible-playbook capstone/deploy.yml` performs a rolling update
- [ ] `ansible-vault view capstone/secrets.yml` shows encrypted data
- [ ] Running the playbook twice shows `changed=0`
- [ ] `bash capstone/validation/validate.sh` passes all checks

---

## Getting Started

```bash
# 1. Review the starter files
ls capstone/starter/

# 2. Build your solution in capstone/solution/ or in ~/playbooks/capstone/

# 3. When done, validate
bash capstone/validation/validate.sh
```

## Hints

- Start with the database role (other components depend on it)
- Use `group_vars` for environment-specific config
- Test each role individually before combining them
- Use `--check` mode frequently to verify before applying

---

## Solution

If you get stuck, check `capstone/solution/` for a working implementation.
But try to complete it yourself first - that's what builds real skills!
