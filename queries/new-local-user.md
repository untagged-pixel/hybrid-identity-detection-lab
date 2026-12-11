# New local user created (Syslog)

A local account created outside a change window is a common persistence step.

```kusto
Syslog
| where SyslogMessage has "new user:"
| extend newUser = extract(@"name=([^,]+)", 1, SyslogMessage),
         uid = toint(extract(@"UID=(\d+)", 1, SyslogMessage))
| where uid >= 1000
| project TimeGenerated, HostName, newUser, uid
```

## False positives

- Package installation creating a service account with a uid above 1000.
- Legitimate admin provisioning, which is the majority of hits.
- Config management (Ansible, cloud-init) creating accounts at build time.

## Tuning notes

Alone this is noisy. Pair it with a second signal before alerting: the account being added to a
privileged group, or a login as that account within a short window. The `uid >= 1000` filter removes
system accounts but not installer-created ones.

## Status

Validated against a live `useradd -m eviluser` on lab-ubuntu.

## Correlated variant (preferred)

Two-stage: a new account, then that account added to a privileged group within an hour. This is the
version worth alerting on.

```kusto
let newUsers = Syslog
| where SyslogMessage has "new user:"
| extend newUser = extract(@"name=([^,]+)", 1, SyslogMessage)
| project newUser, created = TimeGenerated, HostName;
Syslog
| where SyslogMessage has "to group"
| where SyslogMessage has_any ("sudo", "wheel", "adm")
| extend addedUser = extract(@"add '([^']+)' to group", 1, SyslogMessage)
| join kind=inner newUsers on $left.addedUser == $right.newUser
| where TimeGenerated between (created .. created + 1h)
| project TimeGenerated, HostName, addedUser, created, SyslogMessage
```

Validated against `useradd -m eviluser` followed by `usermod -aG sudo eviluser`.
