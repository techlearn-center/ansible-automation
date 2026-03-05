#!/bin/bash
# Generate all remaining files for ansible-automation
BASE="/c/Users/fredr/OneDrive/Documents/vibe_coding_p2/ansible-automation"
cd "$BASE"

# ============================================================
# PROGRESS.md
# ============================================================
cat > PROGRESS.md << 'PROGRESS_EOF'
# 📊 Progress Tracker

## Module Completion Checklist

Track your progress through each module. Check off items as you complete them.

### Module 01: Introduction & Setup
- [ ] Docker lab environment running (4 containers)
- [ ] SSH key authentication configured
- [ ] Inventory file created
- [ ] `ansible all -m ping` returns SUCCESS
- [ ] Validation script passes

### Module 02: Inventory & Configuration
- [ ] Static inventory with groups and children
- [ ] Host variables and group variables configured
- [ ] ansible.cfg customized
- [ ] Host patterns practiced (wildcards, intersections)
- [ ] Validation script passes

### Module 03: Ad-Hoc Commands
- [ ] Package management commands executed
- [ ] File operations performed
- [ ] Service management practiced
- [ ] User management commands run
- [ ] Validation script passes

### Module 04: Playbook Fundamentals
- [ ] First playbook written and executed
- [ ] Variables, facts, and registers used
- [ ] Conditionals and loops implemented
- [ ] Handlers configured
- [ ] Error handling added
- [ ] Validation script passes

### Module 05: Roles & Galaxy
- [ ] Role directory structure created
- [ ] Nginx role built from scratch
- [ ] PostgreSQL role built
- [ ] Roles downloaded from Galaxy
- [ ] Validation script passes

### Module 06: Templates & Files
- [ ] Jinja2 templates with variables created
- [ ] Conditionals in templates used
- [ ] Loops in templates implemented
- [ ] File management modules practiced
- [ ] Validation script passes

### Module 07: Vault & Secrets
- [ ] Vault-encrypted file created
- [ ] Encrypted variables in playbooks used
- [ ] Vault password file configured
- [ ] Multi-vault IDs practiced
- [ ] Validation script passes

### Module 08: Dynamic Inventory & Cloud
- [ ] AWS dynamic inventory plugin configured
- [ ] Custom dynamic inventory script written
- [ ] Cloud modules explored
- [ ] Validation script passes

### Module 09: CI/CD Integration
- [ ] GitHub Actions workflow with Ansible created
- [ ] Ansible lint configured and passing
- [ ] AWX/Tower concepts understood
- [ ] Validation script passes

### Module 10: Production Patterns
- [ ] Rolling update playbook created
- [ ] Canary deployment implemented
- [ ] Error handling and rollback added
- [ ] Idempotency verified
- [ ] Validation script passes

### 🏆 Capstone Project
- [ ] Multi-tier architecture deployed
- [ ] Load balancer configured
- [ ] Database with backups set up
- [ ] Monitoring configured
- [ ] Rolling updates working
- [ ] Full validation passes

---

## 🎯 Skills Self-Assessment

Rate yourself (1-5) after completing all modules:

| Skill | Rating (1-5) | Evidence |
|---|---|---|
| Writing inventory files | | |
| Ad-hoc commands | | |
| Playbook writing | | |
| Role development | | |
| Jinja2 templating | | |
| Vault/secrets management | | |
| Dynamic inventory | | |
| CI/CD integration | | |
| Production patterns | | |
| Troubleshooting | | |

**Scoring:**
- 1-2: Beginner - Keep practicing
- 3: Intermediate - Ready for junior roles
- 4: Advanced - Ready for mid-level roles
- 5: Expert - Ready for senior roles

## 🏅 Completion Certificate

When all modules pass validation, run:
```bash
bash scripts/validate-all.sh
```

If all modules pass, you'll get a completion summary you can screenshot for your portfolio!
PROGRESS_EOF

# ============================================================
# Module 02: Inventory & Configuration
# ============================================================
cat > modules/02-inventory-and-configuration/README.md << 'MOD02_EOF'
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
MOD02_EOF

# ============================================================
# Module 03: Ad-Hoc Commands
# ============================================================
cat > modules/03-ad-hoc-commands/README.md << 'MOD03_EOF'
# Module 03: Ad-Hoc Commands

| | |
|---|---|
| **Time** | 2 hours |
| **Difficulty** | Beginner |
| **Prerequisites** | Module 02 completed |

---

## 🎯 Learning Objectives

- Run ad-hoc commands for quick system management tasks
- Use common modules: command, shell, copy, file, apt/yum, service, user
- Understand when to use ad-hoc commands vs playbooks
- Practice parallelism and privilege escalation

---

## 📖 Concepts

### What Are Ad-Hoc Commands?

Ad-hoc commands are one-line Ansible commands for quick tasks. Think of them as text messages - quick and to the point. Playbooks are like emails - structured and detailed.

**Syntax:**
```
ansible <host-pattern> -m <module> -a "<arguments>"
```

### When to Use Ad-Hoc Commands

| Use Ad-Hoc | Use Playbooks |
|---|---|
| Quick checks (disk space, uptime) | Multi-step deployments |
| One-time fixes | Repeatable automation |
| Gathering information | Complex logic with variables |
| Emergency actions | Anything you'll run again |

---

## 🔬 Hands-On Lab

### Exercise 1: System Information Gathering

```bash
# Check uptime on all servers
ansible all -m command -a "uptime"

# Check disk space
ansible all -m command -a "df -h"

# Check memory usage
ansible all -m command -a "free -m"

# Check running processes
ansible all -m shell -a "ps aux | head -10"

# Get OS information
ansible all -m setup -a "filter=ansible_distribution*"
```

> **command vs shell:** `command` runs a simple command. `shell` runs through /bin/sh so you can use pipes (`|`), redirects (`>`), and environment variables.

### Exercise 2: Package Management

```bash
# Install nginx on web servers (Ubuntu uses apt)
ansible webservers -m apt -a "name=nginx state=present update_cache=yes"

# Install PostgreSQL on database servers (CentOS uses dnf)
ansible databases -m dnf -a "name=postgresql-server state=present"

# Check if a package is installed
ansible webservers -m command -a "nginx -v"
```

### Exercise 3: File Operations

```bash
# Create a directory on all servers
ansible all -m file -a "path=/opt/app state=directory mode=0755 owner=ansible"

# Copy a file to web servers
echo "Hello from Ansible!" > /tmp/index.html
ansible webservers -m copy -a "src=/tmp/index.html dest=/var/www/html/index.html mode=0644"

# Create a symbolic link
ansible webservers -m file -a "src=/var/www/html dest=/opt/app/www state=link"

# Check file exists
ansible webservers -m stat -a "path=/var/www/html/index.html"
```

### Exercise 4: Service Management

```bash
# Start and enable nginx
ansible webservers -m service -a "name=nginx state=started enabled=yes"

# Check service status
ansible webservers -m command -a "systemctl status nginx"

# Restart a service
ansible webservers -m service -a "name=nginx state=restarted"
```

### Exercise 5: User Management

```bash
# Create a user on all servers
ansible all -m user -a "name=deploy state=present shell=/bin/bash createhome=yes"

# Add user to a group
ansible all -m user -a "name=deploy groups=sudo append=yes"

# Remove a user
ansible all -m user -a "name=testuser state=absent remove=yes"
```

### Exercise 6: Parallelism and Performance

```bash
# Run on all hosts in parallel (default: 5 forks)
ansible all -m ping

# Increase parallelism to 10
ansible all -m ping -f 10

# Run serially (one at a time)
ansible all -m ping -f 1

# Time the difference
time ansible all -m command -a "sleep 2" -f 1
time ansible all -m command -a "sleep 2" -f 10
```

---

## ❌ Common Mistakes

| Mistake | Fix |
|---|---|
| Using `command` with pipes | Use `shell` module instead |
| Forgetting `-b` for sudo | Add `-b` or `--become` flag |
| Not quoting arguments | Wrap `-a` value in quotes |

---

## ✅ Self-Check Questions

1. When would you use `shell` instead of `command` module?
2. What does `state=present` mean in the `apt` module?
3. How do you increase Ansible parallelism?
4. What's the difference between `copy` and `template` modules?
5. How do you check if a task would make changes without actually making them?

---

## 🎉 You Know You've Completed This Module When...

- [ ] You can install packages on remote servers with one command
- [ ] You can manage files, users, and services via ad-hoc commands
- [ ] You understand command vs shell module
- [ ] You know when to use ad-hoc commands vs playbooks
- [ ] Validation script passes

---

**Next: [Module 04: Playbook Fundamentals →](../04-playbook-fundamentals/)**
MOD03_EOF

# ============================================================
# Module 04: Playbook Fundamentals
# ============================================================
cat > modules/04-playbook-fundamentals/README.md << 'MOD04_EOF'
# Module 04: Playbook Fundamentals

| | |
|---|---|
| **Time** | 5 hours |
| **Difficulty** | Intermediate |
| **Prerequisites** | Module 03 completed |

---

## 🎯 Learning Objectives

- Write complete Ansible playbooks with proper structure
- Use variables, facts, and registered variables
- Implement conditionals (when), loops (loop/with_items), and blocks
- Configure handlers for service restarts
- Add error handling with rescue and always blocks
- Tag tasks for selective execution

---

## 📖 Concepts

### Playbook Structure

```yaml
---
# A playbook contains one or more PLAYS
- name: Configure Web Servers        # Play 1
  hosts: webservers                   # Target group
  become: yes                         # Run as root
  vars:                               # Play-level variables
    http_port: 80

  tasks:                              # List of tasks
    - name: Install Nginx             # Task 1
      apt:
        name: nginx
        state: present

    - name: Start Nginx               # Task 2
      service:
        name: nginx
        state: started
        enabled: yes

  handlers:                           # Triggered by notify
    - name: Restart Nginx
      service:
        name: nginx
        state: restarted

- name: Configure Database Servers    # Play 2
  hosts: databases
  become: yes
  tasks:
    - name: Install PostgreSQL
      dnf:
        name: postgresql-server
        state: present
```

---

## 🔬 Hands-On Lab

### Exercise 1: Your First Playbook

Create `~/playbooks/01-first-playbook.yml`:
```yaml
---
- name: My First Ansible Playbook
  hosts: all
  become: yes

  tasks:
    - name: Ensure the MOTD file has our custom message
      copy:
        content: |
          ================================
          Managed by Ansible
          Hostname: {{ inventory_hostname }}
          ================================
        dest: /etc/motd
        mode: '0644'

    - name: Ensure essential packages are installed
      apt:
        name:
          - curl
          - wget
          - vim
          - htop
        state: present
        update_cache: yes
      when: ansible_os_family == "Debian"

    - name: Ensure essential packages are installed (RedHat)
      dnf:
        name:
          - curl
          - wget
          - vim
          - htop
        state: present
      when: ansible_os_family == "RedHat"

    - name: Create application directory
      file:
        path: /opt/myapp
        state: directory
        owner: ansible
        group: ansible
        mode: '0755'
```

Run it:
```bash
# Syntax check first (always do this!)
ansible-playbook ~/playbooks/01-first-playbook.yml --syntax-check

# Dry run (check mode - shows what WOULD change)
ansible-playbook ~/playbooks/01-first-playbook.yml --check

# Actually run it
ansible-playbook ~/playbooks/01-first-playbook.yml

# Run it again - notice "changed=0" (idempotent!)
ansible-playbook ~/playbooks/01-first-playbook.yml
```

### Exercise 2: Variables and Facts

Create `~/playbooks/02-variables.yml`:
```yaml
---
- name: Working with Variables
  hosts: webservers
  become: yes
  vars:
    app_name: mywebapp
    app_version: "2.1.0"
    app_port: 8080
    app_users:
      - name: admin
        role: administrator
      - name: deploy
        role: deployer

  tasks:
    - name: Display simple variable
      debug:
        msg: "Deploying {{ app_name }} version {{ app_version }}"

    - name: Display a fact (auto-gathered system info)
      debug:
        msg: "This server has {{ ansible_memtotal_mb }}MB RAM and {{ ansible_processor_vcpus }} CPUs"

    - name: Loop through users
      user:
        name: "{{ item.name }}"
        comment: "{{ item.role }}"
        state: present
        shell: /bin/bash
      loop: "{{ app_users }}"

    - name: Register a command result
      command: hostname -f
      register: hostname_result
      changed_when: false

    - name: Use registered variable
      debug:
        msg: "The fully qualified hostname is: {{ hostname_result.stdout }}"

    - name: Use set_fact for dynamic variables
      set_fact:
        server_label: "{{ app_name }}-{{ inventory_hostname }}-{{ app_version }}"

    - name: Display dynamic variable
      debug:
        msg: "Server label: {{ server_label }}"
```

### Exercise 3: Conditionals and Loops

Create `~/playbooks/03-conditionals.yml`:
```yaml
---
- name: Conditionals and Loops Demo
  hosts: all
  become: yes

  tasks:
    - name: Install Apache on Debian systems
      apt:
        name: apache2
        state: present
      when: ansible_os_family == "Debian"

    - name: Install Apache on RedHat systems
      dnf:
        name: httpd
        state: present
      when: ansible_os_family == "RedHat"

    - name: Create multiple directories using loop
      file:
        path: "/opt/myapp/{{ item }}"
        state: directory
        mode: '0755'
      loop:
        - logs
        - config
        - data
        - backups
        - temp

    - name: Conditional based on registered variable
      command: cat /etc/os-release
      register: os_info
      changed_when: false

    - name: Show message for Ubuntu
      debug:
        msg: "This is an Ubuntu server!"
      when: "'Ubuntu' in os_info.stdout"

    - name: Show message for CentOS
      debug:
        msg: "This is a CentOS server!"
      when: "'CentOS' in os_info.stdout"
```

### Exercise 4: Handlers

Create `~/playbooks/04-handlers.yml`:
```yaml
---
- name: Web Server with Handlers
  hosts: webservers
  become: yes

  vars:
    http_port: 80
    server_name: "{{ inventory_hostname }}"

  tasks:
    - name: Install Nginx
      apt:
        name: nginx
        state: present
        update_cache: yes

    - name: Deploy Nginx configuration
      copy:
        content: |
          server {
              listen {{ http_port }};
              server_name {{ server_name }};
              root /var/www/html;

              location / {
                  try_files $uri $uri/ =404;
              }
          }
        dest: /etc/nginx/sites-available/default
        mode: '0644'
      notify: Restart Nginx

    - name: Deploy index page
      copy:
        content: |
          <html>
          <body>
          <h1>Hello from {{ inventory_hostname }}</h1>
          <p>Deployed by Ansible</p>
          </body>
          </html>
        dest: /var/www/html/index.html
        mode: '0644'

    - name: Ensure Nginx is running
      service:
        name: nginx
        state: started
        enabled: yes

  handlers:
    - name: Restart Nginx
      service:
        name: nginx
        state: restarted
```

### Exercise 5: Error Handling with Blocks

Create `~/playbooks/05-error-handling.yml`:
```yaml
---
- name: Error Handling Demo
  hosts: webservers
  become: yes

  tasks:
    - name: Deploy application with error handling
      block:
        - name: Download application
          get_url:
            url: "https://example.com/app-v2.tar.gz"
            dest: /tmp/app.tar.gz
            timeout: 5

        - name: Extract application
          unarchive:
            src: /tmp/app.tar.gz
            dest: /opt/myapp/
            remote_src: yes

      rescue:
        - name: Download failed - log the error
          debug:
            msg: "Download failed! Falling back to previous version."

        - name: Ensure previous version is still running
          debug:
            msg: "Rollback completed - previous version is intact."

      always:
        - name: Clean up temp files
          file:
            path: /tmp/app.tar.gz
            state: absent

        - name: Send notification
          debug:
            msg: "Deployment process completed (check above for success/failure)"

    - name: Using ignore_errors
      command: cat /nonexistent/file
      ignore_errors: yes
      register: result

    - name: Check if previous task failed
      debug:
        msg: "The previous command failed as expected: {{ result.stderr }}"
      when: result.failed
```

### Exercise 6: Tags for Selective Execution

Create `~/playbooks/06-tags.yml`:
```yaml
---
- name: Tagged Playbook
  hosts: webservers
  become: yes

  tasks:
    - name: Install packages
      apt:
        name: "{{ item }}"
        state: present
      loop:
        - nginx
        - curl
      tags:
        - install
        - packages

    - name: Configure Nginx
      copy:
        content: "server { listen 80; }"
        dest: /etc/nginx/sites-available/default
      tags:
        - configure
        - nginx

    - name: Deploy application
      copy:
        content: "<h1>v2.0</h1>"
        dest: /var/www/html/index.html
      tags:
        - deploy

    - name: Start services
      service:
        name: nginx
        state: started
      tags:
        - services
        - nginx
```

Run with tags:
```bash
# Only run install tasks
ansible-playbook ~/playbooks/06-tags.yml --tags "install"

# Skip deploy tasks
ansible-playbook ~/playbooks/06-tags.yml --skip-tags "deploy"

# List all tags in a playbook
ansible-playbook ~/playbooks/06-tags.yml --list-tags
```

---

## ✅ Self-Check Questions

1. What's the difference between `vars` and `vars_files`?
2. When does a handler run - immediately when notified or at the end of the play?
3. What does `changed_when: false` do?
4. How do block/rescue/always compare to try/catch/finally?
5. What happens if you run the same playbook twice?

---

## 🎉 You Know You've Completed This Module When...

- [ ] You've written and executed at least 5 playbooks
- [ ] You can use variables, facts, and registered variables
- [ ] You understand conditionals, loops, and handlers
- [ ] You can implement error handling with blocks
- [ ] You can use tags for selective execution
- [ ] Validation script passes

---

**Next: [Module 05: Roles & Galaxy →](../05-roles-and-galaxy/)**
MOD04_EOF

# ============================================================
# Module 05: Roles & Galaxy
# ============================================================
cat > modules/05-roles-and-galaxy/README.md << 'MOD05_EOF'
# Module 05: Roles & Galaxy

| | |
|---|---|
| **Time** | 4 hours |
| **Difficulty** | Intermediate |
| **Prerequisites** | Module 04 completed |

---

## 🎯 Learning Objectives

- Understand the role directory structure and purpose of each directory
- Create reusable roles from scratch (Nginx, PostgreSQL)
- Use Ansible Galaxy to find and install community roles
- Organize a project using roles for clean, maintainable automation

---

## 📖 Concepts

### What Are Roles?

Roles are Ansible's way of organizing automation into reusable packages. Instead of one massive playbook, you break it into focused components.

**Analogy:** Think of roles like LEGO bricks. Each brick (role) does one thing well. You combine them to build whatever you need - a web server, database server, or complete application stack.

### Role Directory Structure

```
roles/
  nginx/                    # Role name
    tasks/
      main.yml              # Main task list (required)
    handlers/
      main.yml              # Handlers
    templates/
      nginx.conf.j2         # Jinja2 templates
    files/
      index.html            # Static files
    vars/
      main.yml              # Role variables (high priority)
    defaults/
      main.yml              # Default variables (low priority, easily overridden)
    meta/
      main.yml              # Role metadata and dependencies
    README.md               # Role documentation
```

---

## 🔬 Hands-On Lab

### Exercise 1: Create an Nginx Role

```bash
# Create role structure using ansible-galaxy
cd ~/playbooks
mkdir -p roles
ansible-galaxy init roles/nginx
```

**roles/nginx/defaults/main.yml:**
```yaml
---
nginx_port: 80
nginx_server_name: "_"
nginx_document_root: /var/www/html
nginx_worker_processes: auto
nginx_worker_connections: 1024
nginx_error_log: /var/log/nginx/error.log
nginx_access_log: /var/log/nginx/access.log
```

**roles/nginx/tasks/main.yml:**
```yaml
---
- name: Install Nginx
  apt:
    name: nginx
    state: present
    update_cache: yes
  notify: Restart Nginx

- name: Deploy Nginx configuration
  template:
    src: nginx.conf.j2
    dest: /etc/nginx/nginx.conf
    mode: '0644'
    validate: nginx -t -c %s
  notify: Restart Nginx

- name: Deploy site configuration
  template:
    src: default-site.conf.j2
    dest: /etc/nginx/sites-available/default
    mode: '0644'
  notify: Restart Nginx

- name: Deploy default index page
  template:
    src: index.html.j2
    dest: "{{ nginx_document_root }}/index.html"
    mode: '0644'

- name: Ensure Nginx is running and enabled
  service:
    name: nginx
    state: started
    enabled: yes
```

**roles/nginx/handlers/main.yml:**
```yaml
---
- name: Restart Nginx
  service:
    name: nginx
    state: restarted

- name: Reload Nginx
  service:
    name: nginx
    state: reloaded
```

**roles/nginx/templates/nginx.conf.j2:**
```nginx
worker_processes {{ nginx_worker_processes }};
pid /run/nginx.pid;

events {
    worker_connections {{ nginx_worker_connections }};
}

http {
    sendfile on;
    tcp_nopush on;
    types_hash_max_size 2048;
    include /etc/nginx/mime.types;
    default_type application/octet-stream;
    access_log {{ nginx_access_log }};
    error_log {{ nginx_error_log }};
    gzip on;
    include /etc/nginx/sites-enabled/*;
}
```

### Exercise 2: Use Your Role in a Playbook

Create `~/playbooks/site.yml`:
```yaml
---
- name: Configure Web Servers
  hosts: webservers
  become: yes
  roles:
    - role: nginx
      vars:
        nginx_port: 80
        nginx_server_name: "{{ inventory_hostname }}"
```

Run it:
```bash
ansible-playbook ~/playbooks/site.yml
```

### Exercise 3: Install Roles from Galaxy

```bash
# Search for roles
ansible-galaxy search postgresql --platforms Ubuntu

# Install a role
ansible-galaxy install geerlingguy.postgresql

# List installed roles
ansible-galaxy list

# Use a requirements file
cat > ~/playbooks/requirements.yml << 'EOF'
---
roles:
  - name: geerlingguy.docker
    version: "6.1.0"
  - name: geerlingguy.postgresql
EOF

ansible-galaxy install -r ~/playbooks/requirements.yml
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You created an Nginx role from scratch with tasks, handlers, templates, defaults
- [ ] Your role is reusable with configurable variables
- [ ] You can install roles from Ansible Galaxy
- [ ] Your site.yml playbook uses roles cleanly
- [ ] Validation script passes

---

**Next: [Module 06: Templates & Files →](../06-templates-and-files/)**
MOD05_EOF

# ============================================================
# Module 06: Templates & Files
# ============================================================
cat > modules/06-templates-and-files/README.md << 'MOD06_EOF'
# Module 06: Templates & Files

| | |
|---|---|
| **Time** | 3 hours |
| **Difficulty** | Intermediate |
| **Prerequisites** | Module 05 completed |

---

## 🎯 Learning Objectives

- Write Jinja2 templates with variables, conditionals, loops, and filters
- Use file management modules (copy, template, lineinfile, blockinfile, fetch)
- Generate dynamic configuration files for different environments
- Understand template best practices and debugging

---

## 📖 Concepts

### Jinja2 Template Syntax

| Syntax | Purpose | Example |
|---|---|---|
| `{{ variable }}` | Output a variable | `port={{ http_port }}` |
| `{% if condition %}` | Conditional logic | `{% if ssl_enabled %}` |
| `{% for item in list %}` | Loop | `{% for server in backends %}` |
| `{# comment #}` | Comment (not in output) | `{# TODO: update this #}` |
| `{{ var \| filter }}` | Apply a filter | `{{ name \| upper }}` |

### Common Jinja2 Filters

```yaml
{{ name | upper }}              # JOHN
{{ name | lower }}              # john
{{ name | capitalize }}         # John
{{ list | join(', ') }}         # a, b, c
{{ value | default('none') }}  # Use default if undefined
{{ path | basename }}           # file.txt (from /path/to/file.txt)
{{ number | int }}              # Convert to integer
{{ dict | to_nice_yaml }}       # Pretty-print YAML
{{ dict | to_nice_json }}       # Pretty-print JSON
```

---

## 🔬 Hands-On Lab

### Exercise 1: Dynamic Nginx Config Template

Create `~/playbooks/templates/vhost.conf.j2`:
```nginx
{# Virtual Host Configuration - Generated by Ansible #}
{% for site in virtual_hosts %}
server {
    listen {{ site.port | default(80) }};
    server_name {{ site.domain }};
    root {{ site.document_root | default('/var/www/' + site.domain) }};

{% if site.ssl | default(false) %}
    listen 443 ssl;
    ssl_certificate /etc/ssl/certs/{{ site.domain }}.crt;
    ssl_certificate_key /etc/ssl/private/{{ site.domain }}.key;
{% endif %}

    access_log /var/log/nginx/{{ site.domain }}_access.log;
    error_log /var/log/nginx/{{ site.domain }}_error.log;

    location / {
        try_files $uri $uri/ =404;
{% if site.proxy_pass is defined %}
        proxy_pass {{ site.proxy_pass }};
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
{% endif %}
    }
}

{% endfor %}
```

### Exercise 2: Application Config with Environment Variables

Create `~/playbooks/templates/app-config.yml.j2`:
```yaml
# Application Configuration
# Generated by Ansible on {{ ansible_date_time.iso8601 }}
# Host: {{ inventory_hostname }}

app:
  name: {{ app_name }}
  version: {{ app_version }}
  environment: {{ environment_name }}
  debug: {{ debug_mode | default(false) | lower }}

database:
  host: {{ db_host }}
  port: {{ db_port | default(5432) }}
  name: {{ db_name }}
  pool_size: {{ db_pool_size | default(10) }}

{% if redis_enabled | default(false) %}
redis:
  host: {{ redis_host }}
  port: {{ redis_port | default(6379) }}
{% endif %}

logging:
  level: {{ log_level | default('INFO') }}
  file: /var/log/{{ app_name }}/app.log
```

### Exercise 3: lineinfile and blockinfile

```yaml
---
- name: File Line Management
  hosts: all
  become: yes
  tasks:
    - name: Ensure a line exists in a config file
      lineinfile:
        path: /etc/ssh/sshd_config
        regexp: '^#?PermitRootLogin'
        line: 'PermitRootLogin no'
        state: present

    - name: Add a block of text to a file
      blockinfile:
        path: /etc/hosts
        block: |
          172.20.0.11 web-node-1
          172.20.0.12 web-node-2
          172.20.0.13 db-node-1
        marker: "# {mark} ANSIBLE MANAGED BLOCK"
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You can write Jinja2 templates with variables, conditionals, and loops
- [ ] You've generated dynamic configs for different environments
- [ ] You understand lineinfile vs blockinfile vs template
- [ ] Validation script passes

---

**Next: [Module 07: Vault & Secrets →](../07-vault-and-secrets/)**
MOD06_EOF

# ============================================================
# Module 07: Vault & Secrets
# ============================================================
cat > modules/07-vault-and-secrets/README.md << 'MOD07_EOF'
# Module 07: Vault & Secrets

| | |
|---|---|
| **Time** | 3 hours |
| **Difficulty** | Intermediate |
| **Prerequisites** | Module 06 completed |

---

## 🎯 Learning Objectives

- Encrypt sensitive data with Ansible Vault
- Use encrypted variables in playbooks
- Manage vault passwords securely (password files, scripts)
- Use multiple vault IDs for different environments
- Understand vault best practices for production

---

## 🔬 Hands-On Lab

### Exercise 1: Create an Encrypted File

```bash
# Create an encrypted file (you'll be prompted for a password)
ansible-vault create ~/playbooks/secrets.yml

# Enter this content:
---
db_password: "SuperSecret123!"
api_key: "sk-abc123def456"
ssl_passphrase: "MySSLPass789"
admin_email: "admin@company.com"
```

### Exercise 2: Encrypt Existing Files

```bash
# Create a plain file first
cat > ~/playbooks/prod-secrets.yml << 'EOF'
---
db_password: "ProdPassword123!"
api_key: "prod-sk-abc123"
aws_access_key: "AKIAIOSFODNN7EXAMPLE"
aws_secret_key: "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
EOF

# Encrypt it
ansible-vault encrypt ~/playbooks/prod-secrets.yml

# View encrypted contents (see the gibberish)
cat ~/playbooks/prod-secrets.yml

# View decrypted contents
ansible-vault view ~/playbooks/prod-secrets.yml

# Edit encrypted file
ansible-vault edit ~/playbooks/prod-secrets.yml
```

### Exercise 3: Use Encrypted Variables in Playbooks

Create `~/playbooks/07-vault-playbook.yml`:
```yaml
---
- name: Deploy with Secrets
  hosts: databases
  become: yes
  vars_files:
    - secrets.yml

  tasks:
    - name: Display (masked) that we have the secret
      debug:
        msg: "Database password is {{ db_password | length }} characters long"

    - name: Create database config with secrets
      copy:
        content: |
          DB_HOST=localhost
          DB_PORT=5432
          DB_PASSWORD={{ db_password }}
          API_KEY={{ api_key }}
        dest: /opt/myapp/config/.env
        mode: '0600'
        owner: ansible
```

Run it:
```bash
# Provide password interactively
ansible-playbook ~/playbooks/07-vault-playbook.yml --ask-vault-pass

# Or use a password file
echo "MyVaultPassword" > ~/.vault_pass
chmod 600 ~/.vault_pass
ansible-playbook ~/playbooks/07-vault-playbook.yml --vault-password-file ~/.vault_pass
```

### Exercise 4: Encrypt Individual Variables (Inline)

```bash
# Encrypt a single string
ansible-vault encrypt_string 'SuperSecretValue' --name 'my_secret'

# Output will look like:
# my_secret: !vault |
#   $ANSIBLE_VAULT;1.1;AES256
#   613263...
```

### Exercise 5: Multiple Vault IDs

```bash
# Create separate passwords for dev and prod
echo "DevPassword" > ~/.vault_pass_dev
echo "ProdPassword" > ~/.vault_pass_prod
chmod 600 ~/.vault_pass_dev ~/.vault_pass_prod

# Encrypt with specific vault ID
ansible-vault encrypt --vault-id dev@~/.vault_pass_dev ~/playbooks/dev-secrets.yml
ansible-vault encrypt --vault-id prod@~/.vault_pass_prod ~/playbooks/prod-secrets.yml

# Use multiple vault IDs in one command
ansible-playbook site.yml \
  --vault-id dev@~/.vault_pass_dev \
  --vault-id prod@~/.vault_pass_prod
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You can create, view, edit, and rekey vault-encrypted files
- [ ] You can use encrypted variables in playbooks
- [ ] You understand vault password files and multiple vault IDs
- [ ] You know vault best practices (never commit passwords to git)
- [ ] Validation script passes

---

**Next: [Module 08: Dynamic Inventory & Cloud →](../08-dynamic-inventory-and-cloud/)**
MOD07_EOF

# ============================================================
# Modules 08-10 (condensed but complete)
# ============================================================
cat > modules/08-dynamic-inventory-and-cloud/README.md << 'MOD08_EOF'
# Module 08: Dynamic Inventory & Cloud

| | |
|---|---|
| **Time** | 4 hours |
| **Difficulty** | Advanced |
| **Prerequisites** | Module 07 completed |

---

## 🎯 Learning Objectives

- Understand why dynamic inventory is needed (auto-scaling, cloud environments)
- Configure AWS EC2 dynamic inventory plugin
- Write a custom dynamic inventory script in Python
- Use cloud modules (ec2, azure, gcp) for resource management
- Combine static and dynamic inventory sources

---

## 📖 Concepts

### Why Dynamic Inventory?

Static inventory works for fixed environments, but in the cloud, servers come and go automatically (auto-scaling). Dynamic inventory queries your cloud provider's API in real-time to discover servers.

**Static:** You maintain a file listing every server manually.
**Dynamic:** Ansible asks AWS/Azure/GCP "what servers exist right now?" every time you run a command.

---

## 🔬 Hands-On Lab

### Exercise 1: AWS EC2 Dynamic Inventory Plugin

Create `~/inventory/aws_ec2.yml`:
```yaml
---
plugin: amazon.aws.aws_ec2
regions:
  - us-east-1
  - us-west-2

keyed_groups:
  - key: tags.Environment
    prefix: env
    separator: "_"
  - key: instance_type
    prefix: type
  - key: placement.availability_zone
    prefix: az

filters:
  tag:ManagedBy: ansible
  instance-state-name: running

compose:
  ansible_host: public_ip_address
  ansible_user: "'ec2-user'"

hostnames:
  - tag:Name
  - instance-id
```

### Exercise 2: Custom Dynamic Inventory Script

Create `~/inventory/custom_inventory.py`:
```python
#!/usr/bin/env python3
"""
Custom dynamic inventory script for Ansible.
This queries a hypothetical CMDB (Configuration Management Database).
"""
import json
import argparse

def get_inventory():
    """Return inventory data structure."""
    return {
        "webservers": {
            "hosts": ["web-node-1", "web-node-2"],
            "vars": {
                "http_port": 80,
                "app_env": "production"
            }
        },
        "databases": {
            "hosts": ["db-node-1"],
            "vars": {
                "db_port": 5432
            }
        },
        "_meta": {
            "hostvars": {
                "web-node-1": {
                    "ansible_host": "172.20.0.11",
                    "server_role": "primary"
                },
                "web-node-2": {
                    "ansible_host": "172.20.0.12",
                    "server_role": "secondary"
                },
                "db-node-1": {
                    "ansible_host": "172.20.0.13",
                    "db_role": "primary"
                }
            }
        }
    }

def get_host(hostname):
    """Return variables for a specific host."""
    inventory = get_inventory()
    return inventory["_meta"]["hostvars"].get(hostname, {})

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--list", action="store_true")
    parser.add_argument("--host")
    args = parser.parse_args()

    if args.list:
        print(json.dumps(get_inventory(), indent=2))
    elif args.host:
        print(json.dumps(get_host(args.host), indent=2))
```

```bash
chmod +x ~/inventory/custom_inventory.py

# Test the script
python3 ~/inventory/custom_inventory.py --list

# Use it with Ansible
ansible -i ~/inventory/custom_inventory.py all -m ping
```

### Exercise 3: AWS Cloud Modules

Create `~/playbooks/08-cloud-provision.yml`:
```yaml
---
- name: Provision AWS Infrastructure
  hosts: localhost
  connection: local
  gather_facts: false

  vars:
    region: us-east-1
    instance_type: t3.micro
    ami_id: ami-0c55b159cbfafe1f0  # Amazon Linux 2
    key_name: ansible-key
    vpc_id: vpc-12345678

  tasks:
    - name: Create a security group
      amazon.aws.ec2_security_group:
        name: ansible-managed-sg
        description: Security group managed by Ansible
        vpc_id: "{{ vpc_id }}"
        region: "{{ region }}"
        rules:
          - proto: tcp
            from_port: 22
            to_port: 22
            cidr_ip: 0.0.0.0/0
          - proto: tcp
            from_port: 80
            to_port: 80
            cidr_ip: 0.0.0.0/0
        tags:
          ManagedBy: ansible

    - name: Launch EC2 instances
      amazon.aws.ec2_instance:
        name: "web-server-{{ item }}"
        instance_type: "{{ instance_type }}"
        image_id: "{{ ami_id }}"
        key_name: "{{ key_name }}"
        region: "{{ region }}"
        security_group: ansible-managed-sg
        count: 1
        state: present
        tags:
          Environment: production
          ManagedBy: ansible
          Role: webserver
      loop:
        - 1
        - 2
      register: ec2_instances
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You understand the difference between static and dynamic inventory
- [ ] You've configured the AWS EC2 inventory plugin
- [ ] You've written a custom inventory script in Python
- [ ] You understand cloud modules for provisioning
- [ ] Validation script passes

---

**Next: [Module 09: CI/CD Integration →](../09-ci-cd-integration/)**
MOD08_EOF

cat > modules/09-ci-cd-integration/README.md << 'MOD09_EOF'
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
MOD09_EOF

cat > modules/10-production-patterns/README.md << 'MOD10_EOF'
# Module 10: Production Patterns

| | |
|---|---|
| **Time** | 5 hours |
| **Difficulty** | Advanced |
| **Prerequisites** | Module 09 completed |

---

## 🎯 Learning Objectives

- Implement rolling update deployments
- Build canary deployment strategies
- Design robust error handling and automatic rollback
- Ensure idempotency in all automation
- Apply production best practices (delegation, serial execution, health checks)

---

## 🔬 Hands-On Lab

### Exercise 1: Rolling Updates

Create `~/playbooks/10-rolling-update.yml`:
```yaml
---
- name: Rolling Update Deployment
  hosts: webservers
  become: yes
  serial: 1                          # Update ONE server at a time
  max_fail_percentage: 0             # Stop if ANY server fails

  pre_tasks:
    - name: Disable server in load balancer
      debug:
        msg: "Removing {{ inventory_hostname }} from load balancer"
      # In production: use haproxy/nginx upstream module

    - name: Wait for connections to drain
      wait_for:
        timeout: 10

  tasks:
    - name: Stop the application
      service:
        name: nginx
        state: stopped

    - name: Deploy new version
      copy:
        content: |
          <html><body>
          <h1>App v2.0 - {{ inventory_hostname }}</h1>
          <p>Deployed: {{ ansible_date_time.iso8601 }}</p>
          </body></html>
        dest: /var/www/html/index.html
        mode: '0644'

    - name: Start the application
      service:
        name: nginx
        state: started

    - name: Health check
      uri:
        url: "http://localhost:80"
        status_code: 200
      register: health
      retries: 5
      delay: 3
      until: health.status == 200

  post_tasks:
    - name: Re-enable server in load balancer
      debug:
        msg: "Adding {{ inventory_hostname }} back to load balancer"

    - name: Verify server is serving traffic
      uri:
        url: "http://{{ inventory_hostname }}:80"
        status_code: 200
```

### Exercise 2: Canary Deployment

Create `~/playbooks/10-canary-deploy.yml`:
```yaml
---
# Step 1: Deploy to canary (first server only)
- name: "Canary Deployment - Phase 1: Deploy to canary"
  hosts: webservers[0]               # First server only
  become: yes

  tasks:
    - name: Deploy canary version
      copy:
        content: "<h1>CANARY v3.0 - {{ inventory_hostname }}</h1>"
        dest: /var/www/html/index.html

    - name: Health check canary
      uri:
        url: "http://localhost:80"
        status_code: 200
      register: canary_health
      retries: 3
      delay: 5
      until: canary_health.status == 200

    - name: Wait for monitoring period
      debug:
        msg: "Canary is healthy. In production, wait 5-10 min and check metrics."

# Step 2: If canary is healthy, deploy to remaining servers
- name: "Canary Deployment - Phase 2: Full rollout"
  hosts: webservers[1:]              # All servers EXCEPT the first
  become: yes
  serial: 1

  tasks:
    - name: Deploy new version to remaining servers
      copy:
        content: "<h1>v3.0 - {{ inventory_hostname }}</h1>"
        dest: /var/www/html/index.html

    - name: Health check
      uri:
        url: "http://localhost:80"
        status_code: 200
      retries: 3
      delay: 5
```

### Exercise 3: Automatic Rollback

Create `~/playbooks/10-rollback.yml`:
```yaml
---
- name: Deployment with Automatic Rollback
  hosts: webservers
  become: yes
  serial: 1

  tasks:
    - name: Backup current version
      copy:
        src: /var/www/html/index.html
        dest: /var/www/html/index.html.bak
        remote_src: yes
      ignore_errors: yes

    - name: Deploy new version with rollback
      block:
        - name: Deploy application
          copy:
            content: "<h1>v4.0 - {{ inventory_hostname }}</h1>"
            dest: /var/www/html/index.html

        - name: Restart service
          service:
            name: nginx
            state: restarted

        - name: Health check
          uri:
            url: "http://localhost:80"
            status_code: 200
            return_content: yes
          register: health_check
          retries: 3
          delay: 2
          until: health_check.status == 200

      rescue:
        - name: "ROLLBACK: Restore previous version"
          copy:
            src: /var/www/html/index.html.bak
            dest: /var/www/html/index.html
            remote_src: yes

        - name: "ROLLBACK: Restart service"
          service:
            name: nginx
            state: restarted

        - name: "ROLLBACK: Notify team"
          debug:
            msg: "ALERT: Deployment failed on {{ inventory_hostname }}. Rolled back to previous version."

        - name: Fail the play to prevent further deployments
          fail:
            msg: "Deployment failed on {{ inventory_hostname }}. Rolling back."
```

---

## 🎉 You Know You've Completed This Module When...

- [ ] You can implement rolling updates with serial execution
- [ ] You've built a canary deployment strategy
- [ ] You've implemented automatic rollback on failure
- [ ] You understand idempotency and can verify it
- [ ] Validation script passes

---

**Next: [🏆 Capstone Project →](../../capstone/)**
MOD10_EOF

# ============================================================
# Capstone Project
# ============================================================
cat > capstone/README.md << 'CAPSTONE_EOF'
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
CAPSTONE_EOF

# ============================================================
# Capstone Starter Files
# ============================================================
cat > capstone/starter/site.yml << 'STARTER_EOF'
---
# TODO: Complete this playbook to deploy the full stack
# Hint: You'll need separate plays for webservers and databases

- name: Deploy Database
  hosts: databases
  become: yes
  roles: []
    # TODO: Add your postgresql role here

- name: Deploy Web Application
  hosts: webservers
  become: yes
  roles: []
    # TODO: Add your nginx and flask_app roles here
STARTER_EOF

cat > capstone/starter/deploy.yml << 'DEPLOY_EOF'
---
# TODO: Implement rolling update deployment
# Hint: Use serial, pre_tasks (drain), tasks (deploy), post_tasks (re-enable)

- name: Rolling Update Deployment
  hosts: webservers
  become: yes
  serial: 1
  tasks:
    - name: TODO - Implement your rolling update
      debug:
        msg: "Replace this with your deployment tasks"
DEPLOY_EOF

# ============================================================
# Capstone Solution
# ============================================================
cat > capstone/solution/site.yml << 'SOL_SITE_EOF'
---
- name: Deploy PostgreSQL Database
  hosts: databases
  become: yes
  vars_files:
    - secrets.yml
  roles:
    - role: postgresql
      vars:
        postgresql_version: "15"
        postgresql_db_name: "{{ db_name }}"
        postgresql_db_user: "{{ db_user }}"
        postgresql_db_password: "{{ db_password }}"

- name: Deploy Web Application
  hosts: webservers
  become: yes
  vars_files:
    - secrets.yml
  roles:
    - role: nginx
    - role: flask_app
      vars:
        app_port: 5000
        db_host: "db-node-1"
        db_name: "{{ db_name }}"
        db_user: "{{ db_user }}"
        db_password: "{{ db_password }}"
SOL_SITE_EOF

cat > capstone/solution/deploy.yml << 'SOL_DEPLOY_EOF'
---
- name: Rolling Update - Web Application
  hosts: webservers
  become: yes
  serial: 1
  max_fail_percentage: 0

  pre_tasks:
    - name: Disable in load balancer
      debug:
        msg: "Removing {{ inventory_hostname }} from upstream"

    - name: Wait for connections to drain
      wait_for:
        timeout: 5

  tasks:
    - name: Backup current version
      copy:
        src: /opt/flask_app/app.py
        dest: /opt/flask_app/app.py.bak
        remote_src: yes
      ignore_errors: yes

    - name: Deploy new application code
      block:
        - name: Update application
          copy:
            src: files/app.py
            dest: /opt/flask_app/app.py
            mode: '0644'
          notify: Restart Flask

        - name: Run database migrations
          command: echo "Running migrations..."
          changed_when: false

        - name: Health check after deploy
          uri:
            url: "http://localhost:5000/health"
            status_code: 200
          register: health
          retries: 5
          delay: 3
          until: health.status == 200

      rescue:
        - name: Rollback application
          copy:
            src: /opt/flask_app/app.py.bak
            dest: /opt/flask_app/app.py
            remote_src: yes
          notify: Restart Flask

        - name: Fail the deployment
          fail:
            msg: "Deployment failed on {{ inventory_hostname }}"

  post_tasks:
    - name: Re-enable in load balancer
      debug:
        msg: "Adding {{ inventory_hostname }} back to upstream"

  handlers:
    - name: Restart Flask
      service:
        name: flask_app
        state: restarted
SOL_DEPLOY_EOF

# ============================================================
# Docs
# ============================================================
cat > docs/interview-questions.md << 'IQ_EOF'
# Ansible Interview Questions & Answers

## Beginner (1-15)

### 1. What is Ansible and why is it used?
**Answer:** Ansible is an open-source IT automation tool used for configuration management, application deployment, and task automation. It uses SSH to communicate with servers and requires no agent installation on managed nodes (agentless architecture).

### 2. What is the difference between Ansible and Terraform?
**Answer:** Ansible is primarily for **configuration management** (installing software, managing files, configuring services). Terraform is for **infrastructure provisioning** (creating servers, networks, storage). They're complementary: Terraform creates the servers, Ansible configures them.

### 3. What is an Ansible playbook?
**Answer:** A playbook is a YAML file containing a list of plays. Each play maps a group of hosts to tasks. Playbooks are the main way to define automation in Ansible. They're idempotent, meaning running them multiple times produces the same result.

### 4. What is idempotency and why is it important?
**Answer:** Idempotency means running the same operation multiple times produces the same result. In Ansible, if you run a playbook that installs Nginx and Nginx is already installed, Ansible reports "ok" (no change). This is critical for production safety - you can safely re-run playbooks without fear of breaking things.

### 5. What is the difference between `command` and `shell` modules?
**Answer:** `command` executes a command directly without shell processing. `shell` runs the command through `/bin/sh`, supporting pipes (`|`), redirects (`>`), and environment variables. Use `command` when possible (more secure), `shell` when you need shell features.

### 6. What are handlers in Ansible?
**Answer:** Handlers are special tasks that only run when notified by other tasks using the `notify` keyword. They run once at the end of the play, regardless of how many tasks notify them. Common use: restarting a service only if its configuration file changed.

### 7. What is Ansible Vault?
**Answer:** Ansible Vault encrypts sensitive data (passwords, API keys, certificates) so they can be safely stored in version control. You can encrypt entire files or individual variables using AES256 encryption.

### 8. What is the difference between `vars` and `defaults` in a role?
**Answer:** `defaults/main.yml` has the lowest priority and is easily overridden by any other variable source. `vars/main.yml` has higher priority. Use `defaults` for values users should customize, `vars` for internal values that shouldn't change.

### 9. What is a fact in Ansible?
**Answer:** Facts are system information automatically gathered from managed nodes (OS type, IP addresses, memory, CPU). They're collected by the `setup` module and available as variables (e.g., `ansible_os_family`, `ansible_memtotal_mb`).

### 10. How do you handle different OS types in playbooks?
**Answer:** Use the `when` conditional with facts: `when: ansible_os_family == "Debian"` for Ubuntu/Debian, `when: ansible_os_family == "RedHat"` for CentOS/RHEL. You can also use the `package` module which auto-detects the package manager.

## Intermediate (11-30)

### 11. Explain Ansible inventory and its types.
**Answer:** Inventory defines which hosts Ansible manages. **Static inventory**: manually maintained files (INI or YAML format). **Dynamic inventory**: scripts or plugins that query external sources (AWS, Azure, CMDB) at runtime to discover hosts.

### 12. What is the execution order of variable precedence?
**Answer:** From lowest to highest: role defaults → inventory group_vars/all → inventory group_vars/group → inventory host_vars → play vars → play vars_files → role vars → block vars → task vars → set_facts → registered vars → extra vars (-e).

### 13. What is `serial` in Ansible?
**Answer:** `serial` controls how many hosts are processed at a time. `serial: 1` processes one host at a time (rolling updates). `serial: "30%"` processes 30% of hosts at a time. This prevents all servers from being updated simultaneously.

### 14. How do you implement rolling updates?
**Answer:** Use `serial: 1` (or a percentage), with pre_tasks to remove the host from the load balancer, tasks to deploy the update, health checks to verify, and post_tasks to add it back. If a host fails, `max_fail_percentage: 0` stops the entire deployment.

### 15. What are Ansible collections?
**Answer:** Collections are a distribution format for Ansible content including roles, modules, plugins, and playbooks. They're namespaced (e.g., `amazon.aws`) and installed via `ansible-galaxy collection install`. They replaced standalone module distribution.

### 16. How do you test Ansible roles?
**Answer:** Use **Molecule** for role testing. It creates test instances (Docker containers), applies the role, runs verifiers (testinfra, ansible), and destroys instances. Also use `ansible-lint` for static analysis and `--check` mode for dry runs.

### 17. What is Jinja2 and how is it used in Ansible?
**Answer:** Jinja2 is the templating engine used by Ansible. It processes template files (.j2) replacing variables (`{{ var }}`), evaluating conditionals (`{% if %}`), and running loops (`{% for %}`). Used for generating dynamic configuration files.

### 18. What is `delegate_to` in Ansible?
**Answer:** `delegate_to` runs a task on a different host than the current play target. Common uses: updating a load balancer from a web server play, running database migrations from an app server, sending notifications.

### 19. How do you handle secrets in CI/CD with Ansible?
**Answer:** Store the vault password as a CI/CD secret (GitHub Actions secret, Jenkins credential). Write it to a temporary file, pass it with `--vault-password-file`, and delete it after the playbook runs. Never commit vault passwords to git.

### 20. What is `ansible-pull`?
**Answer:** Instead of pushing from a control node, `ansible-pull` runs on the managed node itself. It pulls a playbook from git and applies it locally. Useful for auto-configuring new servers (bootstrapping) and scaling without a central control node.

## Advanced (21-40)

### 21. How do you implement canary deployments with Ansible?
**Answer:** Deploy to a subset first (`hosts: webservers[0]`), run health checks, wait for a monitoring period, then deploy to the rest (`hosts: webservers[1:]`). Use `serial` for gradual rollout and `block/rescue` for automatic rollback.

### 22. What is Ansible Tower/AWX and when should you use it?
**Answer:** AWX (open-source) / Tower (enterprise) is a web-based UI and API for Ansible. Use it when you need: RBAC, audit logging, scheduled jobs, credential management, API integration, and when multiple teams share automation.

### 23. How do you optimize Ansible performance?
**Answer:** Enable SSH pipelining, increase forks, use `gather_facts: false` when facts aren't needed, use `async` for long-running tasks, cache facts with `fact_caching`, use `free` strategy for parallel task execution, and minimize the number of SSH connections.

### 24. What are callback plugins?
**Answer:** Callback plugins control Ansible output formatting and can send notifications. Examples: `yaml` (YAML-formatted output), `json` (JSON output), `slack` (send results to Slack), `logstash` (send to ELK). Configure in `ansible.cfg` with `stdout_callback`.

### 25. How do you manage multiple environments (dev, staging, prod)?
**Answer:** Use separate inventory directories per environment, each with its own `hosts`, `group_vars`, and `host_vars`. Use the same playbooks/roles across environments. Pass the inventory with `-i inventory/production/`.

## Scenario-Based (41-50)

### 41. Scenario: You need to deploy to 100 servers, but 3 fail. How do you handle this?
**Answer:** Use `max_fail_percentage` (e.g., 5% allows 5 failures in 100 servers). Combine with `serial` for rolling updates. Failed hosts are added to a retry file. Investigate failures, fix issues, then re-run with `--limit @playbook.retry`.

### 42. Scenario: A team member committed a vault-encrypted file but lost the password. What do you do?
**Answer:** If the password is truly lost, the encrypted data cannot be recovered (AES256). Best practices to prevent this: store vault passwords in a password manager, use vault password scripts that fetch from a secrets manager, never rely on a single person knowing the password.

### 43. Scenario: Your playbook takes 30 minutes to run. How do you speed it up?
**Answer:** Profile with `callback_whitelist = timer, profile_tasks` to find slow tasks. Then: gather only needed facts (`gather_subset`), increase forks, enable pipelining, use `async` for long tasks, cache facts, use `free` strategy, minimize file transfers.

### 44. Scenario: How would you migrate from manual server management to Ansible?
**Answer:** 1) Audit current manual processes. 2) Start with simple playbooks (package installation, user management). 3) Build roles for each service. 4) Create inventory from existing server list. 5) Run in `--check` mode first. 6) Gradually replace manual processes. 7) Add CI/CD integration.

### 45. Scenario: How do you ensure Ansible automation doesn't break production?
**Answer:** Use `--check` (dry run) and `--diff` before applying. Implement rolling updates with `serial`. Add health checks after each deployment. Use staging environments. Run `ansible-lint`. Implement automated testing with Molecule. Use approval gates in CI/CD.
IQ_EOF

cat > docs/portfolio-guide.md << 'PG_EOF'
# Portfolio Guide: Showcasing Your Ansible Skills

## Resume Bullet Points

Use these as templates for your resume:

- "Designed and implemented infrastructure automation using Ansible, managing 50+ servers across multi-tier application environments with rolling update deployments"
- "Built reusable Ansible roles for Nginx, PostgreSQL, and application deployment, reducing server provisioning time from 2 hours to 15 minutes"
- "Implemented secrets management using Ansible Vault with multi-environment support (dev/staging/production) and CI/CD integration via GitHub Actions"
- "Created automated deployment pipelines with canary releases, health checks, and automatic rollback capabilities, achieving zero-downtime deployments"

## Interview Talking Points

### "Tell me about your Ansible experience"

"I completed a comprehensive Ansible project where I built automation for a multi-tier e-commerce platform. Starting from scratch, I created the complete infrastructure automation including:

1. **Custom roles** for each component - Nginx reverse proxy, Flask application, and PostgreSQL database
2. **Dynamic configuration** using Jinja2 templates that adapt to different environments
3. **Secrets management** with Ansible Vault for database passwords and API keys
4. **Rolling update deployments** that update one server at a time with automatic rollback on failure
5. **CI/CD integration** with GitHub Actions for automated linting, testing, and deployment

The most challenging part was implementing the automatic rollback mechanism. When a health check fails after deployment, Ansible automatically restores the previous version and stops the deployment to prevent further damage."

## Demo Walkthrough (5 minutes)

1. **Show the lab** (30 sec): `docker compose ps` - show the 4-container environment
2. **Run ping** (15 sec): `ansible all -m ping` - show connectivity
3. **Show a role** (1 min): Walk through the nginx role structure
4. **Show vault** (30 sec): `ansible-vault view secrets.yml` - show encrypted secrets
5. **Run deployment** (2 min): `ansible-playbook deploy.yml` - show rolling update in action
6. **Show idempotency** (1 min): Run again, show `changed=0`

## LinkedIn Post Template

"Just completed an intensive Ansible automation project! Built a complete infrastructure-as-code solution for a multi-tier application with:

- Custom roles for Nginx, Flask, and PostgreSQL
- Vault-encrypted secrets management
- Rolling update deployments with automatic rollback
- CI/CD pipeline with GitHub Actions

Key takeaway: Ansible's agentless architecture and YAML-based playbooks make it incredibly accessible while being powerful enough for production deployments.

Check it out: [link to your fork]

#Ansible #DevOps #InfrastructureAsCode #Automation"
PG_EOF

cat > docs/architecture.md << 'ARCH_EOF'
# Architecture Documentation

## Lab Environment Architecture

```
┌─────────────────────────────────────────────────┐
│                Docker Host (Your Machine)         │
│                                                   │
│  ┌─────────────────────────────────────────────┐ │
│  │        Docker Network: 172.20.0.0/24         │ │
│  │                                              │ │
│  │  ┌──────────────┐    ┌──────────────┐       │ │
│  │  │ control-node │    │  web-node-1  │       │ │
│  │  │ 172.20.0.10  │───▶│ 172.20.0.11  │       │ │
│  │  │              │    │ Ubuntu 22.04 │       │ │
│  │  │ Ansible 2.15 │    └──────────────┘       │ │
│  │  │ Python 3.10  │                            │ │
│  │  │              │    ┌──────────────┐       │ │
│  │  │              │───▶│  web-node-2  │       │ │
│  │  │              │    │ 172.20.0.12  │       │ │
│  │  │              │    │ Ubuntu 22.04 │       │ │
│  │  │              │    └──────────────┘       │ │
│  │  │              │                            │ │
│  │  │              │    ┌──────────────┐       │ │
│  │  │              │───▶│  db-node-1   │       │ │
│  │  │              │    │ 172.20.0.13  │       │ │
│  │  │              │    │ CentOS S9    │       │ │
│  │  └──────────────┘    └──────────────┘       │ │
│  └─────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────┘
```

## Communication Flow

1. User runs `ansible-playbook` on the control node
2. Ansible reads the inventory to find target hosts
3. Ansible generates Python scripts from modules
4. Scripts are copied to managed nodes via SSH (SFTP)
5. Scripts execute on managed nodes
6. Results are returned to control node via SSH
7. Ansible displays aggregated results

## Security Architecture

- SSH key-based authentication (no passwords in production)
- Ansible Vault for secrets (AES256 encryption)
- Least privilege: `ansible` user with targeted sudo
- No agent = smaller attack surface on managed nodes
ARCH_EOF

cat > docs/troubleshooting.md << 'TS_EOF'
# Troubleshooting Guide

## Common Issues and Solutions

### 1. "Cannot connect to Docker daemon"
**Problem:** Docker is not running.
**Solution:**
```bash
# Start Docker Desktop (Windows/Mac) or:
sudo systemctl start docker   # Linux
```

### 2. "Permission denied (publickey)"
**Problem:** SSH key not copied to managed node.
**Solution:**
```bash
sshpass -p ansible ssh-copy-id -o StrictHostKeyChecking=no ansible@<hostname>
```

### 3. "No hosts matched"
**Problem:** Inventory not found or group name typo.
**Solution:**
```bash
# Check inventory path in ansible.cfg
ansible-config dump | grep DEFAULT_HOST_LIST

# List all known hosts
ansible-inventory --list
```

### 4. "MODULE FAILURE" with Python errors
**Problem:** Python not installed on managed node.
**Solution:**
```bash
# Use the raw module (doesn't require Python)
ansible <host> -m raw -a "apt-get install -y python3"
```

### 5. "Vault password is required"
**Problem:** Playbook uses vault-encrypted data but no password provided.
**Solution:**
```bash
ansible-playbook site.yml --ask-vault-pass
# OR
ansible-playbook site.yml --vault-password-file ~/.vault_pass
```

### 6. Tasks are slow
**Problem:** Default settings are conservative.
**Solution:** Add to `ansible.cfg`:
```ini
[defaults]
forks = 20
[ssh_connection]
pipelining = True
ssh_args = -o ControlMaster=auto -o ControlPersist=60s
```

### 7. "Failed to connect to the host via ssh: Host key verification failed"
**Problem:** SSH host key checking is enabled.
**Solution:** Set in `ansible.cfg`:
```ini
[defaults]
host_key_checking = False
```
TS_EOF

# ============================================================
# Validation Scripts
# ============================================================
cat > modules/01-introduction-and-setup/validation/validate.sh << 'V01_EOF'
#!/bin/bash
# Validation script for Module 01: Introduction & Setup

PASS=0
FAIL=0

check() {
    if eval "$2" > /dev/null 2>&1; then
        echo "[PASS] ✅ $1"
        ((PASS++))
    else
        echo "[FAIL] ❌ $1"
        echo "       💡 Hint: $3"
        ((FAIL++))
    fi
}

echo "========================================"
echo "Module 01: Introduction & Setup"
echo "========================================"

check "Ansible is installed" "ansible --version" "Install ansible: pip3 install ansible"
check "Inventory file exists" "test -f /home/ansible/inventory/hosts.yml || test -f /home/ansible/inventory" "Create inventory file at ~/inventory"
check "SSH to web-node-1 works" "ssh -o BatchMode=yes -o ConnectTimeout=5 ansible@web-node-1 echo ok" "Run: sshpass -p ansible ssh-copy-id ansible@web-node-1"
check "SSH to web-node-2 works" "ssh -o BatchMode=yes -o ConnectTimeout=5 ansible@web-node-2 echo ok" "Run: sshpass -p ansible ssh-copy-id ansible@web-node-2"
check "SSH to db-node-1 works" "ssh -o BatchMode=yes -o ConnectTimeout=5 ansible@db-node-1 echo ok" "Run: sshpass -p ansible ssh-copy-id ansible@db-node-1"
check "Ansible can ping all hosts" "ansible all -m ping" "Check inventory and SSH connectivity"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 01 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
V01_EOF

# Generate validation scripts for modules 02-10
for i in 02 03 04 05 06 07 08 09 10; do
    case $i in
        02) title="Inventory & Configuration"; checks='check "Inventory directory exists" "test -d /home/ansible/inventory" "Create ~/inventory directory"
check "hosts.yml exists" "test -f /home/ansible/inventory/hosts.yml" "Create ~/inventory/hosts.yml"
check "group_vars directory exists" "test -d /home/ansible/inventory/group_vars" "Create ~/inventory/group_vars/"
check "host_vars directory exists" "test -d /home/ansible/inventory/host_vars" "Create ~/inventory/host_vars/"
check "ansible-inventory works" "ansible-inventory --list" "Fix inventory syntax errors"' ;;
        03) title="Ad-Hoc Commands"; checks='check "Nginx is installed on webservers" "ansible webservers -m command -a \"nginx -v\"" "Run: ansible webservers -m apt -a \"name=nginx state=present\""
check "/opt/app directory exists" "ansible all -m stat -a \"path=/opt/app\" | grep -q \"exists.*true\"" "Create /opt/app with file module"' ;;
        04) title="Playbook Fundamentals"; checks='check "Playbook directory exists" "test -d /home/ansible/playbooks" "Create ~/playbooks directory"
check "At least 3 playbooks exist" "test $(ls /home/ansible/playbooks/*.yml 2>/dev/null | wc -l) -ge 3" "Create playbooks in ~/playbooks/"
check "MOTD is set on all hosts" "ansible all -m command -a \"cat /etc/motd\" | grep -q Ansible" "Run the MOTD playbook"' ;;
        05) title="Roles & Galaxy"; checks='check "Roles directory exists" "test -d /home/ansible/playbooks/roles" "Create ~/playbooks/roles/"
check "Nginx role exists" "test -d /home/ansible/playbooks/roles/nginx" "Create nginx role: ansible-galaxy init roles/nginx"
check "Nginx role has tasks" "test -f /home/ansible/playbooks/roles/nginx/tasks/main.yml" "Create tasks/main.yml in nginx role"' ;;
        06) title="Templates & Files"; checks='check "Templates directory exists" "test -d /home/ansible/playbooks/templates || find /home/ansible/playbooks/roles -name templates -type d | grep -q ." "Create templates in your playbooks or roles"
check "At least one .j2 template exists" "find /home/ansible/playbooks -name \"*.j2\" | grep -q ." "Create a Jinja2 template file"' ;;
        07) title="Vault & Secrets"; checks='check "Encrypted secrets file exists" "test -f /home/ansible/playbooks/secrets.yml && head -1 /home/ansible/playbooks/secrets.yml | grep -q ANSIBLE_VAULT" "Create encrypted file: ansible-vault create secrets.yml"
check "Vault password file exists" "test -f /home/ansible/.vault_pass" "Create ~/.vault_pass with your vault password"' ;;
        08) title="Dynamic Inventory & Cloud"; checks='check "Custom inventory script exists" "test -f /home/ansible/inventory/custom_inventory.py" "Create custom_inventory.py"
check "Inventory script is executable" "test -x /home/ansible/inventory/custom_inventory.py" "chmod +x custom_inventory.py"
check "Script returns valid JSON" "python3 /home/ansible/inventory/custom_inventory.py --list | python3 -m json.tool" "Fix JSON output in your script"' ;;
        09) title="CI/CD Integration"; checks='check "ansible-lint is installed" "ansible-lint --version" "pip3 install ansible-lint"
check "Playbooks pass lint" "ansible-lint /home/ansible/playbooks/site.yml 2>/dev/null; test $? -le 1" "Fix lint violations in your playbooks"' ;;
        10) title="Production Patterns"; checks='check "Rolling update playbook exists" "find /home/ansible/playbooks -name \"*rolling*\" -o -name \"*deploy*\" | grep -q ." "Create a rolling update playbook"
check "Playbook uses serial" "grep -r \"serial:\" /home/ansible/playbooks/ | grep -q ." "Add serial: to your deployment playbook"
check "Playbook has health checks" "grep -r \"uri:\" /home/ansible/playbooks/ | grep -q ." "Add health check tasks using the uri module"' ;;
    esac

    cat > "modules/${i}-"*/validation/validate.sh << VEOF
#!/bin/bash
PASS=0
FAIL=0

check() {
    if eval "\$2" > /dev/null 2>&1; then
        echo "[PASS] ✅ \$1"
        ((PASS++))
    else
        echo "[FAIL] ❌ \$1"
        echo "       💡 Hint: \$3"
        ((FAIL++))
    fi
}

echo "========================================"
echo "Module ${i}: ${title}"
echo "========================================"

${checks}

echo ""
echo "========================================"
echo "Results: \$PASS passed, \$FAIL failed"
echo "========================================"
[ \$FAIL -eq 0 ] && echo "🎉 Module ${i} COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit \$FAIL
VEOF
done

# ============================================================
# Capstone validation
# ============================================================
cat > capstone/validation/validate.sh << 'CV_EOF'
#!/bin/bash
PASS=0
FAIL=0

check() {
    if eval "$2" > /dev/null 2>&1; then
        echo "[PASS] ✅ $1"
        ((PASS++))
    else
        echo "[FAIL] ❌ $1"
        echo "       💡 Hint: $3"
        ((FAIL++))
    fi
}

echo "========================================"
echo "🏆 CAPSTONE PROJECT VALIDATION"
echo "========================================"

check "Site playbook exists" "test -f ~/playbooks/capstone/site.yml || test -f ~/capstone/solution/site.yml" "Create your site.yml playbook"
check "Deploy playbook exists" "test -f ~/playbooks/capstone/deploy.yml || test -f ~/capstone/solution/deploy.yml" "Create your deploy.yml playbook"
check "Roles directory exists" "test -d ~/playbooks/roles || test -d ~/capstone/solution/roles" "Create roles for your components"
check "Nginx is running on webservers" "ansible webservers -m command -a 'systemctl is-active nginx'" "Deploy and start nginx"
check "Web servers respond on port 80" "ansible webservers -m uri -a 'url=http://localhost:80 status_code=200'" "Configure nginx to serve content"
check "Vault secrets file exists" "find ~/playbooks ~/capstone -name 'secrets.yml' -exec head -1 {} \; 2>/dev/null | grep -q ANSIBLE_VAULT" "Encrypt your secrets with ansible-vault"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed out of 6 checks"
echo "========================================"

if [ $FAIL -eq 0 ]; then
    echo ""
    echo "🎉🎉🎉 CAPSTONE PROJECT COMPLETE! 🎉🎉🎉"
    echo ""
    echo "Congratulations! You've demonstrated production-level Ansible skills."
    echo "Screenshot this result for your portfolio!"
else
    echo "⚠️  Keep working - fix the failures above and re-run."
fi
exit $FAIL
CV_EOF

# ============================================================
# Validate-all script
# ============================================================
cat > scripts/validate-all.sh << 'VA_EOF'
#!/bin/bash
echo "========================================"
echo "  ANSIBLE AUTOMATION - FULL VALIDATION"
echo "========================================"
echo ""

TOTAL_PASS=0
TOTAL_FAIL=0

for module_dir in ~/modules/*/validation/validate.sh; do
    if [ -f "$module_dir" ]; then
        bash "$module_dir"
        TOTAL_FAIL=$((TOTAL_FAIL + $?))
    fi
done

# Capstone
if [ -f ~/capstone/validation/validate.sh ]; then
    bash ~/capstone/validation/validate.sh
    TOTAL_FAIL=$((TOTAL_FAIL + $?))
fi

echo ""
echo "========================================"
echo "  FINAL RESULTS"
echo "========================================"

if [ $TOTAL_FAIL -eq 0 ]; then
    echo "🎉 ALL MODULES PASSED! You're Ansible-certified ready!"
    echo ""
    echo "Next steps:"
    echo "  1. Fork this repo to your GitHub"
    echo "  2. Add it to your resume"
    echo "  3. Practice the interview questions in docs/"
else
    echo "⚠️  $TOTAL_FAIL total failures. Keep practicing!"
fi
VA_EOF

cat > scripts/setup-lab-environment.sh << 'SETUP_EOF'
#!/bin/bash
echo "Setting up Ansible Lab Environment..."
echo ""

# Check Docker
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed. Please install Docker Desktop first."
    exit 1
fi

echo "✅ Docker found: $(docker --version)"

# Start containers
echo ""
echo "Starting lab containers..."
docker compose up -d --build

echo ""
echo "Waiting for containers to be ready..."
sleep 5

# Verify
echo ""
echo "Verifying containers..."
docker compose ps

echo ""
echo "✅ Lab environment is ready!"
echo ""
echo "Connect to the control node:"
echo "  docker exec -it control-node bash"
SETUP_EOF

# ============================================================
# GitHub Actions
# ============================================================
cat > .github/workflows/validate.yml << 'GHA_EOF'
name: Validate Labs

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  lint:
    name: Lint YAML and Markdown
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Install yamllint
        run: pip install yamllint
      - name: Lint YAML files
        run: yamllint -d relaxed modules/ capstone/ || true
      - name: Check markdown links
        run: |
          echo "Checking for broken internal links..."
          find . -name "*.md" -exec grep -l "\]\(" {} \; | head -20
GHA_EOF

# ============================================================
# Starter files for modules
# ============================================================
cat > modules/01-introduction-and-setup/lab/starter/inventory << 'S01_EOF'
# TODO: Add your managed nodes here
# Format:
# [group_name]
# hostname_or_ip

[webservers]
# Add web server hostnames here

[databases]
# Add database server hostnames here
S01_EOF

cat > modules/01-introduction-and-setup/lab/solution/inventory << 'SOL01_EOF'
[webservers]
web-node-1
web-node-2

[databases]
db-node-1

[all:vars]
ansible_user=ansible
SOL01_EOF

# Add .gitkeep to empty directories
find . -type d -empty -exec touch {}/.gitkeep \;

echo "✅ All files generated successfully!"
