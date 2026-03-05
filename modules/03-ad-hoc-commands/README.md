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
