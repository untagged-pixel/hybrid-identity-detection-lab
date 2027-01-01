# Hybrid Identity Detection Lab

**Status:** lab torn down 2027-01-01. This repository is the record; nothing here resolves to a live resource.

A lab, not production. The goal was to reproduce the shape of a small hybrid estate — one non-Azure
Linux host brought into cloud identity, instrumented for collection — and find out where the
misconfigurations actually live and how long they take to surface.

**"Hybrid" here means:** a Linux host joined to Azure via Arc, plus an Entra tenant. No AD Connect, no on-prem domain controller, no Windows endpoints.

## Architecture

```mermaid
flowchart LR
  H[Fedora host / KVM] --> V[Ubuntu 24.04 guest]
  V -->|azcmagent| A[Azure Arc]
  A --> SP[Entra service principal<br/>Connected Machine Onboarding]
  A --> AMA[Azure Monitor Agent]
  AMA --> DCR[DCR: Linux Syslog<br/>auth, authpriv, daemon]
  SUB[Subscription activity log] --> DIAG[Diagnostic setting]
  LAW[Log Analytics: lab-law]
  DIAG --> LAW
  API[Logs Ingestion API] --> DCE[Data Collection Endpoint]
  DCE --> DCR2[DCR: custom stream]
  DCR --> LAW
  DCR2 --> LAW
  LAW --> SEN[Microsoft Sentinel]

```

## Detections

| Query | Catches | ATT&CK | Tuning |
| --- | --- | --- | --- |
| `queries/auth-bruteforce.md` | Repeated failed authentication against a host | T1110 | Threshold and source allowlist in file |
| `queries/mfa-fatigue.md` | Burst of MFA prompts against one identity | T1621 | Separates decline from approve-then-use |
| `queries/new-local-user.md` | Local account creation on the Linux host | T1136.001 | Expected service accounts excluded |

## Build log and findings

The lab is documented as it was built, including what broke.

- `docs/build-notes.md` - connector apply failure and the resolution
- `docs/incident-eicar.md` - EICAR alert timeline, detection through triage
- `docs/remediation-ssh-ciphers.md` - SSH cipher remediation, with the shadow-read false positives it produced

## Limitations

- Not reproducible without a tenant and subscription; Arc onboarding, DCR and Sentinel are all tenant-bound.
- One Linux host, one guest. Nothing here exercises scale.
- No Kerberos coverage — the guest authenticates by SSH key, so ticket-based detections go untested.
- Syslog is blind to file writes. The EICAR detection came from the Defender for Endpoint agent, not the Syslog DCR.
- Entra ID P2 was trial licensing, so Conditional Access and PIM behaviour is trial-shaped, not production-shaped.

## What I'd do differently in production

- One DCR per facility rather than per host, so the syslog noise floor is tunable centrally.
- Route the custom table through the same DCR as syslog instead of a second ingestion path — two paths meant two places to break.
- Keep analytics rule queries in source control and deploy them, rather than typing them into the portal where a truncated save passes silently.

---

Built by Benjamin Huffaker.
