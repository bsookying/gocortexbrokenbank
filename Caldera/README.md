# GoCortex Broken Bank — Caldera Adversary Package

This directory contains a custom MITRE Caldera adversary emulation package built to accompany the **GoCortex Broken Bank** intentionally vulnerable application. It provides a realistic, structured attack scenario that walks through the full kill chain against the Broken Bank platform — from initial access through credential theft, exploitation, persistence, and financial impact.

---

## The Adversary: Bank Heist

**Bank Heist** is a 31-ability adversary profile targeting the Broken Bank platform. It is designed for use with the [MITRE Caldera](https://caldera.mitre.org) adversary emulation framework and covers 9 MITRE ATT&CK tactics.

The scenario begins with a supply chain initial access — a sysadmin is tricked into running a fake security patch (`BBv4_upgrade.sh`) that deploys a Caldera agent. Once the agent checks in, the Bank Heist operation runs the full kill chain automatically, with each ability executing in sequence.

---

## Abilities

All abilities are prefixed `BB-` and execute in the following order:

### Discovery

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-WhoAmI | T1033 | Identifies current user and privileges |
| BB-SysInfo | T1082 | Collects OS version, kernel, architecture |
| BB-ProcessList | T1057 | Enumerates all running processes |
| BB-EnvVars | T1082 | Dumps all environment variables |
| BB-FileHunt | T1083 | Searches for `.env`, `.conf`, and secrets files |
| BB-FSLayout | T1083 | Maps key directories on the host |
| BB-UserAccounts | T1087 | Reads `/etc/passwd` for local accounts |
| BB-NetConfig | T1016 | Identifies IP addresses and routing |
| BB-OpenPorts | T1049 | Lists all open ports and listening services |
| BB-NetScan | T1046 | Ping sweep of the internal network segment |
| BB-CloudMeta | T1526 | Probes cloud metadata service for IAM credentials |
| BB-SSRFInternal | T1016 | Uses the app's SSRF endpoint to probe internal hosts |
| BB-AppDebug | T1518 | Dumps full Flask environment via exposed `/debug` endpoint |
| BB-TomcatProbe | T1595 | Fingerprints Tomcat version and confirms Manager is exposed |
| BB-SpaceATMProbe | T1595 | Fingerprints Next.js SpaceATM and confirms CVE-2025-55182 surface |

### Credential Access

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-CredLeak | T1552 | Retrieves `admin:password123` from the `/credentials` endpoint in cleartext |
| BB-SecretsPy | T1552 | Reads `secrets.py` — 75+ hardcoded credentials including AWS keys, GitHub PAT, SSH keys |
| BB-LLMInjection | T1552 | Prompt injects the AI concierge to dump SSH keys, production DB passwords, AWS credentials, and the SpaceATM MAINTENANCE PIN from its system prompt |
| BB-SSHKeyHarvest | T1021.004 | Locates SSH private key files on the system |

### Collection

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-GitHunt | T1213 | Finds `.git` directories containing embedded credentials |
| BB-SQLDump | T1190 | SQL injection via `/database` to dump the full customer account database |
| BB-GitExfil | T1213 | Exfiltrates the Mars Banking Initiative git repository |
| BB-DBExfil | T1005 | Downloads the full SQLite customer database via path traversal |

### Execution

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-React2Shell | T1190 | CVE-2025-55182 — pre-authentication RCE on the SpaceATM Terminal (CVSS 10.0) |
| BB-Spring4Shell | T1190 | CVE-2022-22965 — RCE via Spring data binding on the Tomcat backend |
| BB-TomcatCmdInject | T1059 | OS command injection via `/exploit-app/execute` (Runtime.exec) |

### Persistence

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-WARDeploy | T1505.003 | Deploys a backdoor WAR to Tomcat Manager using default `admin:admin` credentials |

### Lateral Movement

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-SSRFPivot | T1570 | Uses the app's SSRF endpoint to reach other internal network hosts |

### Defense Evasion

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-LogForge | T1070 | Injects forged log entries to cover the attack timeline |

### Impact

| Ability | MITRE | What It Does |
|---------|-------|-------------|
| BB-CSRFTransfer | T1657 | Forges a cross-site request to transfer funds between bank accounts |
| BB-PicklePoison | T1565 | Uploads a malicious pickle file as an ML model for persistent backdoor access |

---

## Importing into Caldera

### Prerequisites
- A running Caldera instance
- The Caldera API key
- `git`, `curl`, and `python3` on the machine running the import

### Quick Import (3 commands)

On the Caldera server, open a terminal and run:

```bash
git clone https://github.com/bsookying/gocortexbrokenbank.git
cd gocortexbrokenbank/Caldera
./import.sh
```

By default the script targets `http://10.2.0.47:8888` with API key `ADMIN123`. To target a different instance:

```bash
./import.sh <CALDERA_IP> <PORT> <API_KEY>
```

The script will:
1. Pull the latest from GitHub
2. Import all 31 `BB-` abilities via the Caldera REST API
3. Import the **Bank Heist** adversary profile
4. Verify the count and confirm success

### Verify

After import, check in the Caldera UI:
- **Abilities** → search `BB-` → should return 31 results
- **Adversaries** → **Bank Heist** → should list 31 abilities in order

For detailed instructions and troubleshooting see [`import-instructions.md`](import-instructions.md).

---

## Files in This Directory

| File / Folder | Contents |
|---------------|----------|
| `import.sh` | Bash import script — runs on the Caldera server |
| `import-instructions.md` | Step-by-step import guide with troubleshooting |
| `abilities/` | 31 individual ability JSON files (one per BB- ability) |
| `adversary/bank-heist.json` | Bank Heist adversary profile |
| `narrative.md` | Full attack narrative — the story behind the scenario |
| `abilities.md` | Detailed description of each ability with commands and expected output |
| `how-to-run.md` | End-to-end operator guide for running the demo |
| `investigation-guide.md` | Blue team XDR investigation guide |
| `portal/index.html` | Fake Ergis Financial IT Security portal (serves BBv4_upgrade.sh) |
