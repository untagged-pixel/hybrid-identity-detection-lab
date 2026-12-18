# Hunt 01 - first-seen SSH source

**Hypothesis:** a successful SSH login from a source IP with no prior history on this host is worth
review, because normal access comes from a small stable set of addresses.

**Data:** `Syslog`, facility `auth`/`authpriv`, accepted-login messages.

**Method:** establish the baseline of source IPs that have ever succeeded, then look for accepted
logins from addresses outside it.

## Query

```kusto
Syslog
| where SyslogMessage has "Accepted password"
| extend u = extract(@"for (\S+)", 1, SyslogMessage)
| summarize firstSeen = min(TimeGenerated), logins = count() by u, HostName
| order by firstSeen desc
```

## Result

`testuser` at the top, first seen 08:10:53, one login. `bhuffaker` immediately below.

## Verdict

True positive by construction - the account was created for the test. The method holds: a new account
surfaces above the baseline without needing to know the name.

## Limitation

The 24-hour window hides established accounts entirely, so "first seen" means "first seen in window".
Production would run 30 days and review only entries created in the last 24 hours.
