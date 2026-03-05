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
