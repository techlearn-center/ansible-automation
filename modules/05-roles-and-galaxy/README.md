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
