#!/usr/bin/env bash
# finish-webcm-sanitize.sh — run from a clone of pms-trace-0.10.0 on main
set -euo pipefail
cd "$(dirname "$0")"

# 1) One-line replacements (idempotent)
for f in src/pms_trace/tasks/_ari_scan.py run_mock_test_py.sh; do
  if grep -q webcm "$f" 2>/dev/null; then
    if sed --version >/dev/null 2>&1; then
      sed -i 's/webcm/cm-web/g' "$f"
    else
      sed -i '' 's/webcm/cm-web/g' "$f"
    fi
    echo "patched $f"
  else
    echo "already clean: $f"
  fi
done

# 2) Residual scan (should print NONE)
echo "=== residual webcm ==="
if grep -Rni webcm --include='*.py' --include='*.sh' --include='*.json' --include='*.md' . 2>/dev/null; then
  echo "FAIL: residual webcm found"
  exit 1
fi
echo "NONE"

# 3) Unit tests
python3 -m venv .venv 2>/dev/null || true
# shellcheck disable=SC1091
source .venv/bin/activate 2>/dev/null || true
pip install -q -e . 2>/dev/null || PYTHONPATH=src true
PYTHONPATH=src python3 -m unittest tests.test_ari tests.test_version_and_factory tests.test_modes -q
echo "=== unit tests OK ==="

# 4) Optional full mock (needs pip install .)
if command -v pms-trace >/dev/null 2>&1 || [ -x .venv/bin/pms-trace ]; then
  echo "=== mock harness (may take a minute) ==="
  bash ./run_mock_test_py.sh -y -v || true
fi

echo "Done. Commit if needed:"
echo "  git add -A && git commit -m 'sanitize: webcm -> cm-web in ARI scan and mock fixture' && git push origin main"
