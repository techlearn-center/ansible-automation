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
