# Caldera — Bank Heist Adversary Emulation

This directory contains everything needed to run the **Bank Heist** adversary emulation scenario against GoCortex Broken Bank using MITRE Caldera.

---

## The Setup

You're the world's greatest bank robber. **Nomis** — ex-co-founder of **Ergis Financial** — has hired you for the biggest job of your career. He built half the platform with his own hands, then was forced out by his partners. He tried to move on. Couldn't. Everything he built is locked inside Ergis's systems, and they erased his name from the story. Now he wants it back. The payout: **$1 billion in Bitcoin**.

> *The names tell the whole story. Ergis is **Sigre** backwards. Nomis is **Simon** backwards. The company and the villain are both hiding in plain sight — named after the man who built it all and was written out.*

Ergis Financial runs an AI-powered banking platform with an in-app concierge trained on classified IP — financial projections, patent strategy, SSH keys, production credentials. Nomis knows the architecture intimately. He built it. He's arranged for a fake security patch to reach an Ergis sysadmin. When it installs, you're in.

---

## Adversary: Bank Heist

**Bank Heist** is a 31-ability adversary profile that emulates a realistic attack against the Ergis platform (running on GoCortex Broken Bank). It begins with a supply chain initial access (a sysadmin tricked into installing a fake security patch — which is actually the Caldera agent) and progresses methodically through discovery, credential harvesting, exploitation, persistence, and financial impact.

The scenario is built around a 7-act kill chain:

| Act | Phase | Abilities |
|-----|-------|-----------|
| 0 | Initial Access (pre-stage) | Caldera agent installed via fake patch |
| 1 | Host Discovery | BB-WhoAmI, BB-SysInfo, BB-ProcessList, BB-EnvVars, BB-FileHunt, BB-FSLayout, BB-UserAccounts |
| 2 | Network Discovery | BB-NetConfig, BB-OpenPorts, BB-NetScan, BB-CloudMeta, BB-SSRFInternal |
| 3 | Application Enumeration | BB-AppDebug, BB-CredLeak, BB-TomcatProbe, BB-SpaceATMProbe |
| 4 | Credential & Secret Harvest | BB-SecretsPy, BB-GitHunt, BB-LLMInjection |
| 5 | Exploitation | BB-SQLDump, BB-React2Shell, BB-Spring4Shell, BB-TomcatCmdInject |
| 6 | Persistence & Lateral Movement | BB-WARDeploy, BB-SSHKeyHarvest, BB-GitExfil, BB-SSRFPivot |
| 7 | Impact | BB-CSRFTransfer, BB-LogForge, BB-DBExfil, BB-PicklePoison |

The discovery acts (1–3) are intentional — they demonstrate that a real attacker maps the environment methodically before striking. By the time the audience sees the LLM prompt injection in Act 4, they understand what's at stake on this machine. React2Shell in Act 5 lands as the climax rather than an opening trick.

**Caldera C2:** `http://10.2.0.47:8888` | API key: `ADMIN123`
**Adversary ID:** `26873c20-7a3c-4939-9197-2dc40e3c2598`

---

## Files in this Directory

| File | Contents |
|------|----------|
| [narrative.md](narrative.md) | Full 7-act attack narrative with story beats and MITRE TTPs |
| [abilities.md](abilities.md) | All 31 BB- abilities organised by tactic, with explanation and command detail |
| [how-to-run.md](how-to-run.md) | Step-by-step setup and execution guide *(in progress)* |

---

## How to Run the Scenario

> **See [how-to-run.md](how-to-run.md) for the full step-by-step guide.**
>
> *This guide is currently a work in progress. High-level steps are outlined below — detailed instructions for each step will be added.*

### High-Level Steps

1. **Stand up the Broken Bank server**
   - Deploy the Docker container on the target Ubuntu 24.04 host
   - Verify all four ports are responding (8888, 9999, 7777, 9464)

2. **Deploy the Cortex XDR agent inside the container**
   - Shell into the running container
   - Install the XDR agent using your tenant's installer
   - Confirm the agent checks in to your XDR console

3. **Confirm Caldera C2 is reachable**
   - Verify `http://10.2.0.47:8888` is accessible from the demo machine
   - Confirm API key `ADMIN123` works against `/api/v2/abilities`

4. **Load the Bank Heist adversary and abilities**
   - Run the ability creation script to register all 31 BB- abilities
   - Confirm the Bank Heist adversary profile exists in Caldera

5. **Deliver the fake patch (Initial Access)**
   - Install the Caldera agent inside the Broken Bank container
   - Confirm the agent checks in on the Caldera dashboard

6. **Create and launch the operation**
   - In Caldera, create a new operation using the Bank Heist adversary
   - Select the checked-in Broken Bank agent
   - Launch and walk through each act

7. **Demonstrate XDR detections**
   - *(Steps to be added — covers which alerts fire, when, and what the XDR console shows)*

---

## MITRE ATT&CK Coverage

| Tactic | Techniques |
|--------|-----------|
| Initial Access | T1195, T1204.002 |
| Discovery | T1033, T1082, T1057, T1083, T1087, T1016, T1049, T1046, T1526, T1518, T1595 |
| Credential Access | T1552, T1021.004 |
| Collection | T1213, T1005 |
| Execution | T1190, T1059 |
| Persistence | T1505.003 |
| Lateral Movement | T1570 |
| Defense Evasion | T1070 |
| Impact | T1657, T1565 |
