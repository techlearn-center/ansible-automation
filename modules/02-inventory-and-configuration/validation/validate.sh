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
echo "Module 02: Inventory & Configuration"
echo "========================================"

check "Inventory directory exists" "test -d /home/ansible/inventory" "Create ~/inventory directory"
check "hosts.yml exists" "test -f /home/ansible/inventory/hosts.yml" "Create ~/inventory/hosts.yml"
check "group_vars directory exists" "test -d /home/ansible/inventory/group_vars" "Create ~/inventory/group_vars/"
check "host_vars directory exists" "test -d /home/ansible/inventory/host_vars" "Create ~/inventory/host_vars/"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 02 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
