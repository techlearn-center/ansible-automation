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
echo "Module 10: Production Patterns"
echo "========================================"

check "Rolling update playbook exists" "find /home/ansible/playbooks -name \"*rolling*\" -o -name \"*deploy*\" | grep -q ." "Create a rolling update playbook"
check "Playbook uses serial" "grep -r \"serial:\" /home/ansible/playbooks/" "Add serial: to your deployment playbook"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 10 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
