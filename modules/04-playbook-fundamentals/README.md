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
