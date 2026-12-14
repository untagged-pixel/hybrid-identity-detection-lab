# Service principal credential added (AuditLogs)

A credential added to an app registration is a durable persistence path: the attacker can then
authenticate as the application independently of any user account.

```kusto
AuditLogs
| where OperationName has "Certificates and secrets management"
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend actorApp = tostring(InitiatedBy.app.displayName)
| extend appName = tostring(TargetResources[0].displayName)
| project TimeGenerated, OperationName, actor, actorApp, appName, Result
```

## Higher signal variant

Filter to changes made by a human rather than automation:

```kusto
AuditLogs
| where OperationName has "Certificates and secrets management"
| where isempty(tostring(InitiatedBy.app.displayName))
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend appName = tostring(TargetResources[0].displayName)
| project TimeGenerated, actor, appName, Result
```

## False positives

- CI/CD pipelines rotating secrets on a schedule - the biggest source of noise.
- Certificate renewal automation.
- Terraform or Bicep runs that manage app credentials declaratively.
- Routine admin rotation with no incident behind it.

## Tuning notes

`InitiatedBy.app` populated means automation; empty means a person. That split is the whole
difference between a page and a ticket. Baseline which apps legitimately rotate, then alert on the
rest.

## Status

Validated against a live client-secret addition on lab-arc-onboard: actor and app name both extracted.
