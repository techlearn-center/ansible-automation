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
