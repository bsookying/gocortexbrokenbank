# Bank Heist — Caldera Adversary + Import Guide

## Files

- `bank-heist.json` — the Bank Heist adversary profile (31 abilities in kill-chain order)

---

## How to Import into a New Caldera Instance

You need:
- A running Caldera instance
- Its API key (default: `ADMIN123`)
- `curl` or the import script below

### Option A — Import Script (Linux/Mac)

```bash
#!/bin/bash
CALDERA="http://<CALDERA_IP>:8888"
KEY="ADMIN123"

echo "[*] Importing BB- abilities..."
for f in abilities/*.json; do
    name=$(python3 -c "import json,sys; print(json.load(open('$f'))['name'])")
    curl -s -X POST "$CALDERA/api/v2/abilities" \
        -H "KEY: $KEY" \
        -H "Content-Type: application/json" \
        -d @"$f" > /dev/null
    echo "  Imported: $name"
done

echo "[*] Importing Bank Heist adversary..."
curl -s -X POST "$CALDERA/api/v2/adversaries" \
    -H "KEY: $KEY" \
    -H "Content-Type: application/json" \
    -d @adversary/bank-heist.json > /dev/null

echo "[+] Done. Verify at $CALDERA"
```

Save as `import.sh`, make executable, and run:
```bash
chmod +x import.sh
./import.sh
```

### Option B — PowerShell (Windows/Jumpbox)

```powershell
$CALDERA = "http://<CALDERA_IP>:8888"
$KEY = "ADMIN123"
$headers = @{"KEY"=$KEY; "Content-Type"="application/json"}

# Import abilities
Get-ChildItem "Caldera\abilities\*.json" | ForEach-Object {
    $body = Get-Content $_.FullName -Raw
    Invoke-WebRequest "$CALDERA/api/v2/abilities" -Method POST -Headers $headers -Body $body -UseBasicParsing | Out-Null
    Write-Output "Imported: $($_.BaseName)"
}

# Import adversary
$body = Get-Content "Caldera\adversary\bank-heist.json" -Raw
Invoke-WebRequest "$CALDERA/api/v2/adversaries" -Method POST -Headers $headers -Body $body -UseBasicParsing | Out-Null
Write-Output "Imported: Bank Heist adversary"
```

### Option C — Caldera UI (manual)

1. Navigate to `http://<CALDERA_IP>:8888` → log in
2. Go to **Abilities** → click **Import**
3. Upload each JSON file from `Caldera/abilities/`
4. Go to **Adversaries** → click **Import**
5. Upload `Caldera/adversary/bank-heist.json`

### Verify

```bash
curl -s -H "KEY: ADMIN123" http://<CALDERA_IP>:8888/api/v2/abilities | python3 -c "
import json,sys
abilities = json.load(sys.stdin)
bb = [a for a in abilities if a['name'].startswith('BB-')]
print(f'BB- abilities found: {len(bb)}')
"
```

Expected: `BB- abilities found: 31`
