# Hunt 03 - accounts created but never used

**Hypothesis:** local accounts created and never logged into are dormant attack surface - they keep
their credentials, are rarely reviewed, and are a quiet persistence path.

**Data:** `Syslog`, `new user:` events joined against `Accepted password` events.

**Method:** leftanti join - accounts that appear in creation but never in a successful login.

## Query

```kusto
let created = Syslog
| where SyslogMessage has "new user:"
| extend u = extract(@"name=([^,]+)", 1, SyslogMessage)
| where u !in ("root", "syslog", "messagebus", "uuidd")
| project u, created = TimeGenerated, HostName;
let logged = Syslog
| where SyslogMessage has "Accepted password"
| extend u = extract(@"for (\S+)", 1, SyslogMessage)
| summarize lastLogin = max(TimeGenerated) by u;
created
| join kind=leftanti logged on u
| project created, HostName, u
```

## Result

`dormantuser`, created 08:14:57 on lab-ubuntu, no login. Nothing else qualified - `eviluser` predates the
window and `testuser` has logged in.

## Verdict

Method holds: a created-never-used account surfaced with no prior knowledge of its name.

## Limitations

- Finds *never used*, not *stale*. A single login removes an account from the result permanently, so
  it will not catch an account used once and abandoned - the more common dormant case. A time-since-last-login
  variant is needed for that.
- System accounts are excluded by a hardcoded name list. `uid < 1000` is the more robust filter.
- Window-bound: an account created before the window and never used is invisible.
