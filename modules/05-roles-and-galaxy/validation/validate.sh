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
echo "Module 05: Roles & Galaxy"
echo "========================================"

check "Roles directory exists" "test -d /home/ansible/playbooks/roles" "Create ~/playbooks/roles/"
check "Nginx role exists" "test -d /home/ansible/playbooks/roles/nginx" "Create nginx role with ansible-galaxy init"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 05 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
