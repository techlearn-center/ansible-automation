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
echo "Module 04: Playbook Fundamentals"
echo "========================================"

check "Playbook directory exists" "test -d /home/ansible/playbooks" "Create ~/playbooks directory"
check "At least 3 playbooks exist" "test $(ls /home/ansible/playbooks/*.yml 2>/dev/null | wc -l) -ge 3" "Create playbooks in ~/playbooks/"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 04 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
