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
