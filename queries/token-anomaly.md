# Anomalous token / token issuer anomaly (AADUserRiskEvents)

Token theft and replay: a stolen refresh token used from elsewhere, or a token signed by an unexpected
issuer. Entra's Protection engine flags these; the detection is surfacing them.

```kusto
AADUserRiskEvents
| where RiskEventType in ("anomalousToken", "tokenIssuerAnomaly")
| project TimeGenerated, UserPrincipalName, RiskEventType, RiskLevel, IpAddress, Location
```

## Higher signal variant

Only High risk, or any risk on a privileged account:

```kusto
let privileged = dynamic(["admin@example.com"]);
AADUserRiskEvents
| where RiskEventType in ("anomalousToken", "tokenIssuerAnomaly")
| where RiskLevel == "high" or UserPrincipalName in (privileged)
| project TimeGenerated, UserPrincipalName, RiskEventType, RiskLevel, IpAddress
```

## False positives

- Normal token lifetime behaviour after a long-idle session resumes.
- Corporate egress changing mid-session.
- Legitimate device change with an existing refresh token.

## Tuning notes

This relies on Entra ID Protection's own detections, so it is a surfacing query, not a detector - it
inherits their false positive rate and their blind spots. Token replay against a first-party app with
a valid token may produce no risk event at all. Correlate with `SigninLogs` on the same IP and session.

## Status

Written, untested - the table exists via the Entra ID Protection connector but no risk events have
been generated in this tenant.
