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
