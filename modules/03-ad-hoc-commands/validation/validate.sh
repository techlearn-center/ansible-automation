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
echo "Module 03: Ad-Hoc Commands"
echo "========================================"

check "Nginx installed on webservers" "ansible webservers -m command -a \"nginx -v\"" "Install nginx with apt module"
check "/opt/app directory exists" "ansible all -m stat -a \"path=/opt/app\"" "Create /opt/app with file module"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 03 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
