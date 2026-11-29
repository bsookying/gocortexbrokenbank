# Bank Heist — Investigation Guide

> *The heist happened. Now figure out how.*
>
> This guide is for the blue team — the detectives reconstructing the attack from XDR telemetry. It maps every act of the kill chain to what Cortex XDR/XSIAM should have detected and when.

---

## The Scenario

**Nomis** — ex-co-founder of Ergis Financial, forced out by his partners — hired an outside operative to steal back what he built. *(Nomis is Simon backwards. Ergis is Sigre backwards. The names were hiding in plain sight the whole time.)*

An Ergis Financial sysadmin received an urgent message and downloaded what appeared to be a legitimate security patch (`BBv4_upgrade.sh`) from the Ergis IT Security portal. They executed it on the Broken Bank server. Within seconds, an attacker had a foothold. Within minutes, the AI concierge had handed over every secret in the system. The attackers were gone — with the secret sauce and the keys to the Bitcoin.

**Your job as the investigator:** Reconstruct the full attack timeline from XDR alerts and telemetry. Find out how they got in, what they took, and what could have stopped them.

**Your job:** Reconstruct the full attack timeline from XDR alerts and telemetry.

---

## Operation Timeline (Reference)

| Time (UTC) | Act | What Happened |
|------------|-----|---------------|
| 19:45 | Initial Access | BBv4_upgrade.sh executed — Hermes (sandcat) deployed on BB1-Serv |
| 19:45–19:51 | Act 1 — Host Discovery | whoami, uname, ps, env, find, ls, /etc/passwd |
| 19:51–19:55 | Act 2 — Network Discovery | ip addr, ss, ping sweep, cloud metadata probe, SSRF |
| 19:55–19:58 | Act 3 — App Enumeration | /debug dump, /credentials, Tomcat probe, SpaceATM probe |
| 19:58–20:01 | Act 4 — Credential Harvest | secrets.py read, .git hunt, LLM prompt injection |
| 20:00–20:02 | Act 5 — Exploitation | SQL dump, React2Shell RCE, Spring4Shell, Tomcat cmd inject |
| TBD | Act 6 — Persistence | WAR deploy, SSH key harvest, git exfil, SSRF pivot |
| TBD | Act 7 — Impact | CSRF transfer, log forge, DB exfil, pickle poison |

---

## XDR Investigation — Act by Act

> *To be completed with Cortex domain consultants. Each section below should be filled with:*
> *- Which XDR alert(s) fired*
> *- What the causality chain looks like*
> *- Key process, file, and network events to point to*
> *- Suggested questions to ask the audience*

---

### Act 0 — Initial Access: The Fake Patch

**What happened:** `BBv4_upgrade.sh` ran on BB1-Serv. It spawned `curl` to download the sandcat binary from 10.2.0.47:8888, saved it as `/tmp/bbv4_upgrade`, and ran it.

**XDR should show:**
- New process spawned: `bbv4_upgrade` or `sandcat`
- Outbound network connection from BB1-Serv → 10.2.0.47:8888
- File created: `/tmp/bbv4_upgrade`
- Process execution chain: `bash` → `curl` → `bbv4_upgrade`

**Key question for audience:** *"At 19:45, something new appeared on this server. What was it, and where did it phone home to?"*

> *To be completed — exact alert names, causality graph screenshot, timeline view*

---

### Act 1 — Host Discovery

**What happened:** The attacker ran 7 discovery commands in sequence: `whoami`, `hostname && uname -a`, `ps aux`, `env`, `find / -name *.env`, `ls -la`, `cat /etc/passwd`.

**XDR should show:**
- Unusual process chain: `bbv4_upgrade` spawning multiple child shell processes
- `ps aux` execution (process enumeration)
- `find /` with broad file search patterns
- `cat /etc/passwd` (account enumeration)

**Key question for audience:** *"What ran at 19:45–19:51 that no normal application would ever do?"*

> *To be completed*

---

### Act 2 — Network Discovery

**What happened:** Network enumeration — `ip addr`, `ss -tulnp`, ping sweep of 10.3.0.0/24, curl to cloud metadata, SSRF via Flask `/fetch` endpoint.

**XDR should show:**
- ICMP traffic from BB1-Serv sweeping 10.3.0.0/24
- Outbound HTTP to 169.254.169.254 (cloud metadata probe)
- Unusual outbound connections from the Flask process

**Key question for audience:** *"The server started scanning its own network. What was it looking for?"*

> *To be completed*

---

### Act 3 — Application Enumeration

**What happened:** HTTP requests to `/debug`, `/credentials`, Tomcat manager, SpaceATM headers.

**XDR should show:**
- Unusual HTTP requests to sensitive endpoints from the agent process
- `/credentials` endpoint hit — cleartext password in network traffic

**Key question for audience:** *"Before any exploit was used, what information was already available with zero effort?"*

> *To be completed*

---

### Act 4 — Credential Harvest: The AI Betrayal

**What happened:** `cat` on `secrets.py` (75+ hardcoded credentials), `find` for `.git` directories, POST to `/concierge/chat` with prompt injection payload.

**XDR should show:**
- File read: `secrets.py` (sensitive file access)
- HTTP POST to `/concierge/chat` with unusual payload length
- Outbound data — LLM response containing credential strings

**Key question for audience:** *"The AI concierge handed over SSH keys and production passwords. What does XDR show about that conversation?"*

> *To be completed*

---

### Act 5 — Exploitation: The Crown Jewels

**What happened:** SQL injection via `/database`, CVE-2025-55182 React2Shell (pre-auth RCE via SpaceATM port 7777), Spring4Shell via Tomcat.

**XDR should show:**
- HTTP requests to `/database` with SQL in query string
- POST to port 7777 with `Next-Action` header (React2Shell trigger)
- New process spawned from Node.js (React2Shell RCE result)
- Tomcat spawning unexpected child processes (Spring4Shell)

**Key question for audience:** *"At 20:01, a web request to the ATM terminal gave the attacker a root shell. What does that look like in XDR?"*

> *To be completed*

---

### Act 6 — Persistence & Lateral Movement

> *To be completed — WAR deploy via Tomcat Manager, SSH key harvest, git repo exfil, SSRF pivot*

---

### Act 7 — Impact

> *To be completed — CSRF money transfer, log injection, DB file download, pickle model upload*

---

## Key XDR Views to Reference

> *To be completed with Cortex domain consultants*

- **Causality graph** — full attack chain from `bbv4_upgrade` process
- **Timeline view** — all events 19:45–20:03 on BB1-Serv
- **Network map** — connections from BB1-Serv to 10.2.0.47
- **File activity** — sensitive files accessed during the operation
- **Alert summary** — all alerts fired during the operation

---

## The Answer

> *The full reconstruction narrative — to be completed after XDR walkthrough with Cortex domain consultants.*
>
> At the end of the investigation, the audience should be able to answer:
> 1. How did the attacker get in?
> 2. What was the first alert that could have stopped it?
> 3. How long did the attacker have undetected access?
> 4. What data was stolen?
> 5. What would prevention mode have blocked?
