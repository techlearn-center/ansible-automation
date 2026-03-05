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
echo "Module 06: Templates & Files"
echo "========================================"

check "At least one .j2 template exists" "find /home/ansible/playbooks -name \"*.j2\" | grep -q ." "Create a Jinja2 template file"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 06 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
