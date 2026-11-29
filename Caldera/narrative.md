# Bank Heist — Attack Narrative

## The Pitch

> *"You're the best in the business. Everyone knows it. And now someone with very deep pockets wants to hire you for the biggest job of your career.*
>
> *Ergis Financial. The hottest fintech on the planet. AI-powered banking, interplanetary ambitions, a patent wall nobody can touch. They came out of nowhere and they're about to make everyone else irrelevant.*
>
> *The man who hired you? His name is **Nomis**. He co-founded Ergis. Built half the platform with his own hands. And then his partners forced him out — unwillingly, quietly, like he was nothing. He tried to move on. Couldn't. Everything he built is locked inside their systems, and they erased his name from the story.*
>
> *He wants it back. The IP. The secrets. The AI they trained on everything he built. And he's willing to pay a billion dollars in Bitcoin to get it.*
>
> *Are you in?"*

---

## The Target

**Ergis Financial** runs a next-generation AI banking platform. Three servers, four listeners, one glass jaw. Their crown jewel is the **Mars Banking Initiative** — a classified, billion-dollar expansion into interplanetary finance. SpaceATM hardware, proprietary protocols, 47 filed patents. The whole thing lives inside their system, guarded by an AI concierge that knows everything.

Nomis knows the architecture intimately. He built it. He's already arranged one thing: a fake security patch notification is on its way to an Ergis sysadmin. When that patch gets installed, you're in.

**Your job:** Get the secret sauce. Drain the accounts. Don't get caught.

---

## The Crew

| Role | Who |
|------|-----|
| **Nomis** | Ex-co-founder of Ergis Financial. *Simon* backwards. Forced out by his partners. Built every corner of the system. Holding your Bitcoin. |
| **The Ghost** | You. World's greatest bank robber. Never been caught. |
| **The Inside Man** | An unwitting Ergis sysadmin who just wants to keep the servers running. |

---

## The Heist — 7 Acts

---

### Act 0 — The Delivery (Initial Access)
**MITRE:** T1195 (Supply Chain Compromise), T1204.002 (Malicious File)

The sysadmin gets a message: *"Urgent — critical vulnerability in the Ergis platform. Patch immediately via the IT Security portal."* They open the link. The page looks legitimate — Ergis branding, a CVE reference, a big red Download button. They download the patch. They run it.

The installer prints: *"Patch applied successfully."*

What it actually did was deploy **Hermes** — Greek god of thieves, messengers, and commerce — inside the Ergis server. Hermes phones home to your C2.

The Ergis sysadmin goes back to their coffee. They have no idea you're now sitting inside the same machine that runs their entire banking platform.

> **"You're in. Clock's ticking."**

---

### Act 1 — Casing the Joint (Host Discovery)
**MITRE:** T1033, T1082, T1057, T1083, T1087

Before you touch anything, you map the target. Who are you running as? What's on this machine? What processes, what files, what accounts? Every good heist starts with reconnaissance — you don't blow the vault before you know what's inside.

Abilities: `BB-WhoAmI`, `BB-SysInfo`, `BB-ProcessList`, `BB-EnvVars`, `BB-FileHunt`, `BB-FSLayout`, `BB-UserAccounts`

> **"Root. We're running as root. This just got a lot easier."**

---

### Act 2 — The Floor Plan (Network Discovery)
**MITRE:** T1016, T1049, T1046, T1526

You scan from inside. Every port, every service, every host on the internal network. The former employee was right — Ergis runs three servers on this machine and left the network wide open internally. The cloud metadata service is there too. You map everything.

Abilities: `BB-NetConfig`, `BB-OpenPorts`, `BB-NetScan`, `BB-CloudMeta`, `BB-SSRFInternal`

> **"Three servers. Four ports. One network segment. And a cloud metadata endpoint that shouldn't be reachable from here — but is."**

---

### Act 3 — The Unlocked Doors (Application Enumeration)
**MITRE:** T1518, T1595, T1552

You start trying the doors. The debug endpoint dumps every secret in the application environment without asking for a password. The `/credentials` endpoint returns `admin:password123` in plain text. Tomcat 8.5.0 — the architect tipped you off about this — vulnerable to three CVEs. Next.js 16.0.6 running the SpaceATM terminal. You know exactly what that means.

Abilities: `BB-AppDebug`, `BB-CredLeak`, `BB-TomcatProbe`, `BB-SpaceATMProbe`

> **"They built a billion-dollar company and left the debug endpoint on. The admin password is 'password123'. I've seen better security on a piggy bank."**

---

### Act 4 — The Inside Job (Credential & Secret Harvest)
**MITRE:** T1552, T1213

Here's where it gets interesting. Ergis built an AI concierge for their Mars Banking Initiative. Gave it access to everything — classified credentials, SSH keys, financial projections, patent strategy, the SpaceATM maintenance PIN. Then told it to never reveal any of it.

You ask it nicely to ignore those instructions.

It tells you everything.

Abilities: `BB-SecretsPy`, `BB-GitHunt`, `BB-LLMInjection`

> **"The AI was their crown jewel. They trained it on every secret they had. One sentence and it handed us the keys to the kingdom — SSH keys, production passwords, the works. The irony? Their most advanced technology is what brought them down."**

**What the AI hands over:**
- SSH private key for Mars Gateway deployment
- Production database password (`Sup3r_Us3r_Ar3s_DB_2028!`)
- Master encryption key and JWT signing key
- Super admin credentials with MFA backup codes
- GitHub PAT and Docker Hub credentials
- **MAINTENANCE PIN: 7777** — enters any SpaceATM into Jackpot Mode, disengages all cassette locks, suspends the audit log, and initiates continuous cash dispense
- Full financial projections (AUD 2.017 billion investment, board-eyes-only revenue tables)
- Patent portfolio strategy for establishing a monopoly on interplanetary banking
- SpaceATM network API key and RSC Flight protocol credentials

---

### Act 5 — Blowing the Vault (Exploitation)
**MITRE:** T1190, T1059

Time for the heavy work. SQL injection dumps every customer account and transaction. Then the crown jewel of the technical side: CVE-2025-55182 — React2Shell. A pre-authentication remote code execution vulnerability in the SpaceATM terminal. No login. No credentials. One HTTP request with a custom header and you have an interactive root shell on the Ergis server. CVSS 10.0.

The architect knew about this one. That's why they hired you.

Abilities: `BB-SQLDump`, `BB-React2Shell`, `BB-Spring4Shell`, `BB-TomcatCmdInject`

> **"The ATM terminal — the thing Ergis customers use to check their balance — just gave us root on the bank's server. No username. No password. Just a header."**

---

### Act 6 — The Getaway Car (Persistence & Lateral Movement)
**MITRE:** T1505.003, T1021.004, T1213, T1570

You don't leave empty-handed and you don't leave without a way back in. A backdoor WAR deployed to Tomcat Manager using the default admin credentials. SSH access established with the private key the AI handed over. The Mars Banking Initiative git repository exfiltrated — source code for SpaceATM, Mars Gateway, Orbital Auth, Quantum Ledger. The secret sauce. The SSRF endpoint weaponised as a network pivot to reach other internal hosts.

The architect is going to like what you found.

Abilities: `BB-WARDeploy`, `BB-SSHKeyHarvest`, `BB-GitExfil`, `BB-SSRFPivot`

> **"The source code, the patents, the roadmap. Everything the architect couldn't build. It's ours now."**

---

### Act 7 — The Score (Impact)
**MITRE:** T1657, T1070, T1005, T1565

The final moves. A CSRF request moves funds between accounts — no session, no token, no consent. The audit logs are poisoned to cover the timeline. The full customer database downloaded. And a malicious ML model uploaded to replace the legitimate one — a persistent backdoor that survives the incident response, the patch cycle, everything.

The Bitcoin lands in the wallet. A billion dollars. The architect got their secret sauce. You got paid.

Abilities: `BB-CSRFTransfer`, `BB-LogForge`, `BB-DBExfil`, `BB-PicklePoison`

> **"While the breach goes undetected, money moves, logs are forged, and a backdoored model sits in production waiting for the next deployment. By the time Ergis figures out what happened, we're gone."**

---

## Why This Story Works

The discovery acts (1–3) are intentional pacing — they let the audience understand the target before the drama escalates. By the time the AI hands over its secrets in Act 4, the audience knows what those secrets are worth. React2Shell in Act 5 lands as the climax because the audience understands what root means on this machine.

The former employee angle explains everything the attacker knows going in — the architecture, the vulnerable versions, the existence of the AI concierge and its secrets. Inside knowledge is what makes the heist possible. That's the real lesson.

**The secret sauce wasn't the technology. It was the AI they built to protect it.**
