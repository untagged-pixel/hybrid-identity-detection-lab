# Privileged role assignment added (AuditLogs)

A role assignment, permanent or PIM-eligible, is how access is made durable. The signal is the role
being privileged, not the assignment type.

```kusto
AuditLogs
| where OperationName in ("Add member to role", "Add eligible member to role")
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend target = tostring(TargetResources[0].userPrincipalName)
| extend roleTemplateId = tostring(TargetResources[0].modifiedProperties[0].newValue)
| project TimeGenerated, OperationName, actor, target, roleTemplateId
```

## Higher signal variant

Only the roles worth a page:

```kusto
let privileged = dynamic([
  "62e90394-69f5-4237-9190-012177145e10",  // Global Administrator
  "e8611ab8-c189-46e8-94e1-60213ab1f814",  // Privileged Role Administrator
  "194ae4cb-b126-40b2-bd5b-6091b380977d",  // Security Administrator
  "29232cdf-9323-42fd-ade2-1d097af3e4de"   // Exchange Administrator
]);
AuditLogs
| where OperationName in ("Add member to role", "Add eligible member to role")
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend target = tostring(TargetResources[0].userPrincipalName)
| extend roleTemplateId = tostring(TargetResources[0].modifiedProperties[0].newValue)
| where roleTemplateId in (privileged)
| project TimeGenerated, actor, target, roleTemplateId
```

## False positives

- Onboarding with a standard role bundle.
- Automated IGA or PIM provisioning.
- Temporary eligibility created for a project, never activated.

## Tuning notes

`TargetResources[0].displayName` is empty for this operation, so the role arrives as a template GUID.
Map it with a static `let` of the privileged IDs, as above - that is also what keeps the alert rate
sane. Eligibility versus permanent is not recorded in the audit record, so this fires on both.

## Status

Validated against a live PIM eligible assignment on labuser: actor and target both extracted.
