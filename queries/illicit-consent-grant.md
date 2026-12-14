# Illicit consent grant (AuditLogs)

Consent phishing: a user grants a malicious multi-tenant app access to their mailbox or files, and the
app keeps that access after any password reset.

```kusto
AuditLogs
| where OperationName has "Consent to application"
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend appName = tostring(TargetResources[0].displayName)
| extend appId = tostring(TargetResources[0].id)
| extend consentContext = tostring(AdditionalDetails[0].value)
| project TimeGenerated, actor, appName, appId, consentContext
```

## Higher signal variant

Consent granted by a non-admin user, where the app is not on an approved list:

```kusto
let approved = dynamic(["lab-arc-onboard"]);
AuditLogs
| where OperationName has "Consent to application"
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend appName = tostring(TargetResources[0].displayName)
| where appName !in (approved)
| project TimeGenerated, actor, appName
```

## False positives

- Legitimate SaaS rollout, where IT consents apps in bulk.
- Admin-approved self-service consent under a configured workflow.
- The same app re-consented after a scope change.

## Tuning notes

`AdditionalDetails[0].value` carries the consent context - "Principal" means an admin consented
tenant-wide, which is less suspicious than an individual user consenting for themselves. The real
signal is user consent plus mail or file scopes; those live in `TargetResources[0].modifiedProperties`
and are worth parsing before this is tuned enough to alert.

## Status

Validated against a live admin consent on lab-arc-onboard: actor and app name both extracted.
