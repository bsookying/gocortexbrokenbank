# How to Run the Bank Heist Scenario

> **Status: Work in Progress**
> This guide is being built collaboratively. Sections marked *(to be completed)* will be fleshed out in detail.

---

## Lab Topology

```
Internet / Demo Network
        │
   ┌────▼────┐
   │ Jumpbox │  ← Operator starts here. Contains Demo Script / Operator Guide.
   └────┬────┘
        │
   ┌────▼──────────────────┐    ┌─────────────────────┐
   │ Broken Bank Server    │    │ Caldera C2 Server   │
   │ 10.3.0.51             │    │ 10.2.0.47           │
   │ Docker: Broken Bank   │    │ Caldera + Kali Linux│
   │ Cortex XDR Agent      │    │ SET (phishing)      │
   └───────────────────────┘    └─────────────────────┘
```

---

## Step 1 — Spin Up the Sandbox Environment

> *To be completed — environment provisioning steps, expected startup time, how to verify all systems are reachable.*

---

## Step 2 — Access the Jumpbox

> *To be completed — jumpbox access method (RDP/SSH), credentials, verifying the Demo Script / Operator Guide folder is present.*

The jumpbox is the operator's home base for the entire demo. The `Demo Script / Operator Guide` folder on the jumpbox contains:
- This how-to-run guide
- Caldera ability and adversary export files
- Cortex XDR policy exports
- The Hermes implant package (Caldera agent, pre-built)
- WinSCP or equivalent for file transfers

---

## Step 3 — Configure XDR Policy: Report Only

> **⚠️ Critical demo setup step — to be detailed with Cortex domain consultants.**

For the demo to run end-to-end, XDR must be in **Report Only** mode (not Prevention/Block). This allows the full attack chain to play out while XDR simultaneously builds the causality graph and surfaces detections in real time.

**Why this matters:**
- In block/prevent mode, XDR terminates malicious processes mid-demo — the heist stops, the audience loses the narrative thread
- In report-only mode, every detection fires and is visible in the XDR console, but nothing is blocked — the audience sees the attack AND the detection path simultaneously
- After the demo, switching to prevention mode (or showing a replay) demonstrates the "what XDR would have done" outcome

**Steps:**
1. Log in to Cortex XDR / XSIAM console
2. Navigate to **Endpoints → Policy Management**
3. Create (or select) an **Agent Profile** for the lab environment
4. Set **Malware Security Profile** → `Report Only`
5. Set **Exploit Security Profile** → `Report Only`
6. Save and assign the policy to the Broken Bank server endpoint group

> **Optional:** Pre-built policy exports are available in the repo. Import these instead of configuring from scratch.
>
> *To be completed — exact console navigation paths, policy export/import steps, verification that policy is applied and showing on the endpoint.*

---

## Step 4 — Install Cortex XDR Agent on the Broken Bank Server

1. **On the Cortex XDR / XSIAM console:**
   - Navigate to **Endpoints → Agent Installations**
   - Create a new **Linux Standalone Package** installer (select Kubernetes-compatible package type)
   - Download the installer package

2. **Transfer the package to the jumpbox**
   - Save the downloaded installer to the jumpbox

3. **Transfer from jumpbox to Broken Bank server via WinSCP**
   - Open WinSCP on the jumpbox
   - Connect to `10.3.0.51` with the appropriate credentials
   - Transfer the installer package to the Broken Bank server

4. **On the Broken Bank server, install inside the container:**
   ```bash
   # Shell into the running container
   docker exec -it gocortex-broken-bank bash

   # Run the Cortex XDR agent installer
   # (replace with actual installer filename)
   chmod +x cortex-agent-installer.sh
   ./cortex-agent-installer.sh
   ```

5. **Verify the agent checks in:**
   - Return to the XDR/XSIAM console
   - Navigate to **Endpoints**
   - Confirm the Broken Bank host appears with status **Connected**

> *To be completed — exact installer filename format, any flags required for container install, expected check-in time.*

---

## Step 5 — Apply XDR Policy to Broken Bank Endpoint

1. In the XDR console, navigate to the Broken Bank endpoint
2. Assign the **Report Only** policy profile created in Step 3
3. Verify the policy is applied and active on the endpoint
4. Confirm **Malware** and **Exploit** profiles both show `Report Only`

> *To be completed — exact navigation steps, how to confirm policy propagation.*

---

## Step 6 — Prepare Caldera: Import Abilities and Adversary

The Bank Heist scenario requires 31 custom `BB-` abilities and the **Bank Heist** adversary profile to be loaded into Caldera.

1. **On the jumpbox:** locate the Caldera export files in the Demo Script folder
2. **Transfer to Caldera server (10.2.0.47)** via WinSCP or SCP:
   ```bash
   scp abilities-export.json user@10.2.0.47:/tmp/
   scp adversary-bank-heist.json user@10.2.0.47:/tmp/
   ```
3. **On the Caldera server:** import via the Caldera API or UI
4. **Verify:**
   - Navigate to `http://10.2.0.47:8888` → **Abilities**
   - Confirm all 31 `BB-` abilities are present
   - Navigate to **Adversaries** → confirm **Bank Heist** profile is loaded with 31 abilities in order

> *To be completed — exact import method (API vs UI), ability export format, verification checklist.*

---

## Step 7 — Build and Deliver the Hermes Implant (Initial Access)

### The Implant: Hermes

The Caldera agent for this scenario is named **Hermes** — Greek god of thieves, messengers, and commerce. The name fits the narrative on every level: Hermes is the implant that *delivers* the access while simultaneously *stealing* everything inside. To the sysadmin, it arrives as a routine patch. To the attacker, it's the keys to the vault.

### Delivery Method: Fake Ergis IT Security Portal

Rather than a full phishing email chain, the delivery is simplified for the demo without losing any story impact. A convincing "Ergis IT Security" web page is hosted on the Caldera server. The sysadmin navigates to it, sees an urgent patch notification, clicks Download, and runs the installer. That is Hermes. It phones home. The heist begins.

The audience gets the story — *"the sysadmin was sent a link and downloaded what they thought was a patch"* — with none of the email infrastructure complexity (SMTP relay, spam filters, email client setup).

**Step-by-step:**

**1. Build the Hermes Caldera agent**
1. In Caldera UI, navigate to **Agents** → **Deploy an Agent**
2. Select platform: **Linux**
3. Select agent type (`54ndc47` or the sandcat agent)
4. Copy the one-liner deploy command — this is the payload
5. Wrap it in a shell script named `ergis-platform-patch-v1.5.1.sh`:
   ```bash
   #!/bin/bash
   # Ergis Banking Platform — Critical Security Patch v1.5.1
   # GoCortex Security Team
   echo "[*] Applying Ergis security patch..."
   <CALDERA_AGENT_ONE-LINER_HERE>
   echo "[+] Patch applied successfully."
   ```

**2. Host the fake Ergis IT Security Portal on the Caldera server**

Create a simple HTML page and serve it from the Caldera server (Kali Linux, 10.2.0.47):

```bash
# On the Caldera server
mkdir -p /opt/ergis-portal
cp ergis-platform-patch-v1.5.1.sh /opt/ergis-portal/
cd /opt/ergis-portal

# Create the fake portal page
cat > index.html << 'EOF'
<!DOCTYPE html>
<html>
<head>
  <title>Ergis IT Security — Patch Portal</title>
  <style>
    body { font-family: Arial, sans-serif; background: #0a0f1e; color: #e0e0e0; padding: 60px; }
    .card { background: #1a2035; border: 1px solid #c0392b; border-radius: 8px; padding: 40px; max-width: 600px; margin: auto; }
    h1 { color: #c0392b; } h2 { color: #e0e0e0; }
    .badge { background: #c0392b; color: white; padding: 4px 10px; border-radius: 4px; font-size: 12px; }
    .btn { background: #c0392b; color: white; padding: 14px 28px; border: none; border-radius: 4px; font-size: 16px; cursor: pointer; text-decoration: none; display: inline-block; margin-top: 20px; }
    .btn:hover { background: #a93226; }
    p { color: #aaa; line-height: 1.6; }
  </style>
</head>
<body>
  <div class="card">
    <span class="badge">CRITICAL</span>
    <h1>Ergis Security Advisory</h1>
    <h2>Ergis Banking Platform — Patch v1.5.1</h2>
    <p><strong>Severity:</strong> Critical &nbsp;|&nbsp; <strong>CVE:</strong> CVE-2025-55182 &nbsp;|&nbsp; <strong>Issued:</strong> Ergis IT Security Team</p>
    <p>A critical vulnerability has been identified in the Ergis Banking Platform affecting all deployments running v1.4.x and v1.5.0. Immediate patching is required to prevent remote code execution.</p>
    <p>Please download and apply this patch to all Ergis platform servers immediately. Contact <strong>security@ergis.com</strong> if you encounter any issues.</p>
    <a class="btn" href="ergis-platform-patch-v1.5.1.sh" download>⬇ Download Critical Patch</a>
  </div>
</body>
</html>
EOF

# Serve on port 8080 (Caldera is on 8888, no conflict)
python3 -m http.server 8080
```

**3. Direct the sysadmin to the portal**

The presenter narrates: *"The sysadmin received an urgent message from IT Security with a link to the patch portal."*

Sysadmin opens a browser and navigates to: `http://10.2.0.47:8080`

They see the Ergis IT Security patch page, click **Download Critical Patch**, and run:
```bash
chmod +x ergis-platform-patch-v1.5.1.sh
./ergis-platform-patch-v1.5.1.sh
```

> *To be completed — exact Caldera one-liner format, confirming agent type and C2 callback URL, any additional packaging steps.*

---

## Step 8 — Confirm Hermes Checks In to Caldera

1. Watch the Caldera dashboard at `http://10.2.0.47:8888`
2. When the sysadmin executes the "patch," Hermes phones home
3. Confirm the agent appears in **Agents** with the name **Hermes** and host `10.3.0.51`
4. At this point: **the demo is live**

> **Narrative moment for the presenter:** *"The sysadmin just installed what they thought was a security patch. What they actually installed was Hermes. And Hermes just checked in. We're inside Ergis."*

---

## Step 9 — Launch the Bank Heist Operation

1. In Caldera, navigate to **Operations → New Operation**
2. Name: `Bank Heist — [Date]`
3. Adversary: **Bank Heist**
4. Agent: **Hermes** (on 10.3.0.51)
5. Launch the operation
6. Walk through each act with the audience, pausing between acts to highlight what XDR is seeing

> *To be completed — operation settings, recommended pacing per act, suggested presenter talking points per ability.*

---

## Step 10 — XDR Detections Walkthrough

> *To be completed with Cortex domain consultants.*

For each act of the kill chain, the XDR console should be showing:
- Process creation events and causality chains
- Credential access alerts
- Suspicious child process spawning (web server → shell)
- File write events (webshell drops)
- Network connection events (C2 comms, reverse shells)
- The full attack path / causality graph building in real time

Suggested presenter flow:
1. Run an act in Caldera
2. Switch to XDR console — show what fired
3. Walk the causality chain for that act
4. Repeat for next act

> **Open questions for Cortex domain consultants:**
> - Which specific detection rules cover each ability type in this scenario?
> - What does the causality graph look like for the LLM injection → process spawn chain?
> - Alert-only first then prevention replay, or split-screen simultaneous view?
> - Which XDR response actions to demonstrate (isolate, terminate, remediate)?

---

## Troubleshooting

> *To be completed.*

**Known issues:**
- `llama-cpp-python` SIGILL on CPUs without AVX2 — fix: rebuild with `CMAKE_ARGS="-DGGML_AVX2=OFF -DGGML_AVX=OFF -DGGML_FMA=OFF -DGGML_F16C=OFF" pip install llama-cpp-python==0.3.5 --force-reinstall`, then `supervisorctl restart gunicorn`
- Caldera `/api/v2/health` returns 500 — known quirk, other endpoints work normally
- Tomcat port: inside the container binds to 8080, mapped to 9999 externally via Docker `-p 9999:8080`
