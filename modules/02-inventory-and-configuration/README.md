# Module 02: Inventory & Configuration

| | |
|---|---|
| **Time** | 3 hours |
| **Difficulty** | Beginner |
| **Prerequisites** | Module 01 completed |

---

## 🎯 Learning Objectives

- Create static inventories with groups, children, and variables
- Configure host_vars and group_vars directories
- Customize ansible.cfg for your environment
- Use host patterns to target specific servers
- Understand inventory precedence and variable merging

---

## 📖 Concepts

### Inventory Basics

An inventory tells Ansible which servers to manage. Think of it as your phone's contact list - it organizes servers into groups so you can reach them easily.

**INI Format (Simple):**
```ini
[webservers]
web-node-1 ansible_host=172.20.0.11
web-node-2 ansible_host=172.20.0.12

[databases]
db-node-1 ansible_host=172.20.0.13

[production:children]
webservers
databases
```

**YAML Format (Advanced):**
```yaml
all:
  children:
    webservers:
      hosts:
        web-node-1:
          ansible_host: 172.20.0.11
        web-node-2:
          ansible_host: 172.20.0.12
    databases:
      hosts:
        db-node-1:
          ansible_host: 172.20.0.13
    production:
      children:
        webservers:
        databases:
```

### Variable Precedence

Ansible merges variables from multiple sources. From lowest to highest priority:

1. `group_vars/all` - Applies to every host
2. `group_vars/<group_name>` - Applies to hosts in that group
3. `host_vars/<hostname>` - Applies to a specific host
4. Playbook vars - Defined in the playbook
5. Command line `-e` vars - Highest priority

---

## 🔬 Hands-On Lab

### Step 1: Create a Structured Inventory Directory

```bash
# On the control node
mkdir -p ~/inventory/{host_vars,group_vars}
```

### Step 2: Create the Main Inventory File

```bash
cat > ~/inventory/hosts.yml << 'EOF'
all:
  children:
    webservers:
      hosts:
        web-node-1:
        web-node-2:
    databases:
      hosts:
        db-node-1:
    production:
      children:
        webservers:
        databases:
EOF
```

### Step 3: Create Group Variables

```bash
# Variables for ALL hosts
cat > ~/inventory/group_vars/all.yml << 'EOF'
---
ansible_user: ansible
ntp_server: pool.ntp.org
dns_servers:
  - 8.8.8.8
  - 8.8.4.4
environment_name: lab
EOF

# Variables for webservers group
cat > ~/inventory/group_vars/webservers.yml << 'EOF'
---
http_port: 80
https_port: 443
max_connections: 1000
document_root: /var/www/html
EOF

# Variables for databases group
cat > ~/inventory/group_vars/databases.yml << 'EOF'
---
db_port: 5432
db_name: appdb
db_max_connections: 100
backup_enabled: true
backup_schedule: "0 2 * * *"
EOF
```

### Step 4: Create Host-Specific Variables

```bash
cat > ~/inventory/host_vars/web-node-1.yml << 'EOF'
---
server_role: primary
priority: 1
EOF

cat > ~/inventory/host_vars/web-node-2.yml << 'EOF'
---
server_role: secondary
priority: 2
EOF

cat > ~/inventory/host_vars/db-node-1.yml << 'EOF'
---
db_role: primary
postgresql_version: "15"
EOF
```

### Step 5: Update ansible.cfg

```bash
cat > ~/.ansible.cfg << 'EOF'
[defaults]
inventory = /home/ansible/inventory/hosts.yml
remote_user = ansible
host_key_checking = False
retry_files_enabled = False
stdout_callback = yaml
forks = 10
timeout = 30

[privilege_escalation]
become = True
become_method = sudo
become_user = root
become_ask_pass = False

[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s
EOF
```

### Step 6: Test Host Patterns

```bash
# Target all hosts
ansible all --list-hosts

# Target only webservers
ansible webservers --list-hosts

# Target only databases
ansible databases --list-hosts

# Target specific host
ansible web-node-1 --list-hosts

# Pattern: all hosts NOT in databases
ansible 'all:!databases' --list-hosts

# Pattern: intersection (hosts in BOTH groups)
ansible 'webservers:&production' --list-hosts

# Wildcard pattern
ansible 'web-*' --list-hosts
```

### Step 7: Verify Variables Are Applied

```bash
# Check variables for a specific host
ansible web-node-1 -m debug -a "var=hostvars[inventory_hostname]"

# Check a specific variable
ansible webservers -m debug -a "var=http_port"
ansible databases -m debug -a "var=db_port"
```

---

## ❌ Common Mistakes

| Mistake | Symptom | Fix |
|---|---|---|
| YAML indentation wrong | "Syntax error" | Use 2 spaces, never tabs |
| Missing `---` at top of YAML | Variables not loaded | Always start YAML files with `---` |
| Wrong variable file name | Variables undefined | File must match group/host name exactly |
| Spaces in group names | Parse error | Use underscores instead of spaces |

---

## ✅ Self-Check Questions

1. What's the difference between `host_vars` and `group_vars`?
2. If a variable is defined in both `group_vars/all.yml` and `group_vars/webservers.yml`, which wins?
3. How do you target hosts that are in webservers but NOT in production?
4. What does `forks = 10` in ansible.cfg do?
5. Why enable `pipelining` in SSH connection settings?

---

## 🎉 You Know You've Completed This Module When...

- [ ] You have a structured inventory directory with hosts.yml, group_vars, and host_vars
- [ ] `ansible-inventory --list` shows all groups and variables correctly
- [ ] You can target specific groups using host patterns
- [ ] Variables from group_vars and host_vars are applied correctly
- [ ] Validation script passes

---

**Next: [Module 03: Ad-Hoc Commands →](../03-ad-hoc-commands/)**
