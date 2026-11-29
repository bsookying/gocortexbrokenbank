#!/bin/bash
# ============================================================
# Bank Heist — Caldera Import Script
# Imports all 31 BB- abilities and the Bank Heist adversary
# into a running Caldera instance via REST API.
#
# Run this on the Caldera server or any machine that can
# reach the Caldera API.
# ============================================================

CALDERA_IP="${1:-10.2.0.47}"
CALDERA_PORT="${2:-8888}"
API_KEY="${3:-ADMIN123}"
BASE="http://${CALDERA_IP}:${CALDERA_PORT}"
HEADERS=(-H "KEY: ${API_KEY}" -H "Content-Type: application/json")

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   Bank Heist — Caldera Import               ║"
echo "╚══════════════════════════════════════════════╝"
echo ""
echo "[*] Target: ${BASE}"
echo ""

# ── 1. Pull latest from GitHub ──────────────────────────────
echo "[*] Pulling latest from GitHub..."
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR/.."
git pull origin main --quiet 2>/dev/null || echo "    (not a git repo — using local files)"
cd "$SCRIPT_DIR"
echo ""

# ── 2. Verify files exist ───────────────────────────────────
if [ ! -d "abilities" ] || [ -z "$(ls abilities/*.json 2>/dev/null)" ]; then
    echo "[!] No ability JSON files found in abilities/"
    echo "    Make sure you are running this from the Caldera/ directory."
    exit 1
fi

if [ ! -f "adversary/bank-heist.json" ]; then
    echo "[!] adversary/bank-heist.json not found."
    exit 1
fi

# ── 3. Import abilities ─────────────────────────────────────
echo "[*] Importing abilities..."
SUCCESS=0
FAIL=0

for f in abilities/BB-*.json; do
    NAME=$(python3 -c "import json,sys; print(json.load(open('$f'))['name'])" 2>/dev/null)
    HTTP=$(curl -s -o /dev/null -w "%{http_code}" -X POST "${BASE}/api/v2/abilities" \
        "${HEADERS[@]}" \
        -d @"$f")
    if [ "$HTTP" = "200" ] || [ "$HTTP" = "201" ]; then
        echo "    ✓ ${NAME}"
        ((SUCCESS++))
    else
        echo "    ✗ ${NAME} (HTTP ${HTTP})"
        ((FAIL++))
    fi
done

echo ""
echo "    Abilities: ${SUCCESS} imported, ${FAIL} failed"
echo ""

# ── 4. Import adversary ─────────────────────────────────────
echo "[*] Importing Bank Heist adversary..."
HTTP=$(curl -s -o /dev/null -w "%{http_code}" -X POST "${BASE}/api/v2/adversaries" \
    "${HEADERS[@]}" \
    -d @adversary/bank-heist.json)

if [ "$HTTP" = "200" ] || [ "$HTTP" = "201" ]; then
    echo "    ✓ Bank Heist adversary imported"
else
    echo "    ✗ Adversary import failed (HTTP ${HTTP})"
fi

echo ""

# ── 5. Verify ───────────────────────────────────────────────
echo "[*] Verifying..."
BB_COUNT=$(curl -s "${BASE}/api/v2/abilities" -H "KEY: ${API_KEY}" | \
    python3 -c "import json,sys; a=json.load(sys.stdin); print(len([x for x in a if x['name'].startswith('BB-')]))" 2>/dev/null)
ADV=$(curl -s "${BASE}/api/v2/adversaries" -H "KEY: ${API_KEY}" | \
    python3 -c "import json,sys; a=json.load(sys.stdin); bh=[x for x in a if x['name']=='Bank Heist']; print(bh[0]['name'] if bh else 'NOT FOUND')" 2>/dev/null)

echo "    BB- abilities in Caldera: ${BB_COUNT}/31"
echo "    Bank Heist adversary: ${ADV}"
echo ""

if [ "$BB_COUNT" = "31" ] && [ "$ADV" = "Bank Heist" ]; then
    echo "[+] Import complete. Ready to run the Bank Heist operation."
else
    echo "[!] Something may not have imported correctly. Check above for errors."
fi
echo ""
