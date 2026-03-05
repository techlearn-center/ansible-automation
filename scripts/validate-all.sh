#!/bin/bash
echo "========================================"
echo "  ANSIBLE AUTOMATION - FULL VALIDATION"
echo "========================================"
echo ""

TOTAL_PASS=0
TOTAL_FAIL=0

for module_dir in ~/modules/*/validation/validate.sh; do
    if [ -f "$module_dir" ]; then
        bash "$module_dir"
        TOTAL_FAIL=$((TOTAL_FAIL + $?))
    fi
done

# Capstone
if [ -f ~/capstone/validation/validate.sh ]; then
    bash ~/capstone/validation/validate.sh
    TOTAL_FAIL=$((TOTAL_FAIL + $?))
fi

echo ""
echo "========================================"
echo "  FINAL RESULTS"
echo "========================================"

if [ $TOTAL_FAIL -eq 0 ]; then
    echo "🎉 ALL MODULES PASSED! You're Ansible-certified ready!"
    echo ""
    echo "Next steps:"
    echo "  1. Fork this repo to your GitHub"
    echo "  2. Add it to your resume"
    echo "  3. Practice the interview questions in docs/"
else
    echo "⚠️  $TOTAL_FAIL total failures. Keep practicing!"
fi
