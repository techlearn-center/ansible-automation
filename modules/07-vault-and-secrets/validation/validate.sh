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
echo "Module 07: Vault & Secrets"
echo "========================================"

check "Encrypted secrets file exists" "test -f /home/ansible/playbooks/secrets.yml" "Create: ansible-vault create secrets.yml"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 07 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
