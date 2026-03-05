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
