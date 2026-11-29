# How to Import Bank Heist into Caldera

Run these steps on the Caldera server (or any machine that can reach the Caldera API).

---

## Step 1 — Open a terminal on the Caldera server

RDP or SSH into the Caldera server. Open a terminal and become root:

```bash
sudo su
```

---

## Step 2 — Clone the repo

```bash
cd ~
git clone https://github.com/bsookying/gocortexbrokenbank.git
cd gocortexbrokenbank/Caldera
```

> If you already have the repo cloned, just pull the latest:
> ```bash
> cd ~/gocortexbrokenbank
> git pull origin main
> cd Caldera
> ```

---

## Step 3 — Run the import script

```bash
chmod +x import.sh
./import.sh
```

By default it targets `http://10.2.0.47:8888` with API key `ADMIN123`.

**To target a different Caldera instance:**

```bash
./import.sh <CALDERA_IP> <PORT> <API_KEY>
```

Example:
```bash
./import.sh 192.168.1.50 8888 ADMIN123
```

---

## Step 4 — Watch the output

You'll see each ability imported one by one:

```
╔══════════════════════════════════════════════╗
║   Bank Heist — Caldera Import               ║
╚══════════════════════════════════════════════╝

[*] Target: http://10.2.0.47:8888

[*] Pulling latest from GitHub...

[*] Importing abilities...
    ✓ BB-WhoAmI
    ✓ BB-SysInfo
    ✓ BB-ProcessList
    ... (31 total)

    Abilities: 31 imported, 0 failed

[*] Importing Bank Heist adversary...
    ✓ Bank Heist adversary imported

[*] Verifying...
    BB- abilities in Caldera: 31/31
    Bank Heist adversary: Bank Heist

[+] Import complete. Ready to run the Bank Heist operation.
```

---

## Step 5 — Verify in the Caldera UI

1. Open `http://<CALDERA_IP>:8888` in a browser
2. Go to **Abilities** — search `BB-` — should show 31 results
3. Go to **Adversaries** — **Bank Heist** should be listed with 31 abilities

---

## Troubleshooting

**"HTTP 400" on abilities** — ability already exists. Safe to ignore, existing ability is kept.

**"HTTP 401"** — wrong API key. Check your Caldera `conf/local.yml` for the correct key.

**"No ability JSON files found"** — make sure you're running `import.sh` from inside the `Caldera/` directory.

**python3 not found** — the script uses python3 to parse JSON names. Install with `apt install python3` or replace with `jq` if preferred.
