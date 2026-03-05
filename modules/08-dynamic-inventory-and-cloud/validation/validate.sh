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
echo "Module 08: Dynamic Inventory & Cloud"
echo "========================================"

check "Custom inventory script exists" "test -f /home/ansible/inventory/custom_inventory.py" "Create custom_inventory.py"
check "Script is executable" "test -x /home/ansible/inventory/custom_inventory.py" "chmod +x custom_inventory.py"

echo ""
echo "========================================"
echo "Results: $PASS passed, $FAIL failed"
echo "========================================"
[ $FAIL -eq 0 ] && echo "🎉 Module 08 COMPLETE!" || echo "⚠️  Fix the failures above and re-run."
exit $FAIL
