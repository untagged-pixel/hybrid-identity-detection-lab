# MFA method registered (AuditLogs)

Registering an authentication method is how an attacker makes a stolen password durable. It is the
step after initial access, and it survives a password reset.

```kusto
AuditLogs
| where OperationName in ("Admin registered security info", "User registered security info")
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend target = tostring(TargetResources[0].userPrincipalName)
| project TimeGenerated, OperationName, actor, target
```

## Higher signal variant

Actor and target differ - someone registered a method on another account:

```kusto
AuditLogs
| where OperationName in ("Admin registered security info", "User registered security info")
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| extend target = tostring(TargetResources[0].userPrincipalName)
| where actor != target
| project TimeGenerated, OperationName, actor, target
```

## False positives

- Onboarding a new starter.
- Helpdesk re-registering MFA after a phone change - the largest source.
- Bulk admin registration during a rollout.

## Tuning notes

`actor == target` is self-service and normal. `actor != target` means someone registered a method on
another account, which is worth a look unless it matches a helpdesk pattern. Pair with a sign-in from
a new location or a new device registration to cut the noise further.

## Status

Validated against a live admin registration on labuser: actor and target both extracted, and they
differ as expected.
