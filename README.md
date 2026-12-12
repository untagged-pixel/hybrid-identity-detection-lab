# Hybrid Identity Detection Lab

A lab, not production. The goal was to reproduce the shape of a small hybrid estate — one non-Azure
Linux host brought into cloud identity, instrumented for collection — and find out where the
misconfigurations actually live and how long they take to surface.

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
