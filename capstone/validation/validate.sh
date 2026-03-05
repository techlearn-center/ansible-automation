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
