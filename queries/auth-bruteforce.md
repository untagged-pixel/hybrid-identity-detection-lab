# Auth brute force (Syslog)

Counts failed/invalid SSH auth attempts per host in a 10-minute window and thresholds.

```kusto
Syslog
| where Facility in ("authpriv", "auth")
| where SyslogMessage has_any ("Failed password", "Invalid user")
| summarize attempts = count(), users = make_set(extract(@"for (?:invalid user )?(\S+)", 1, SyslogMessage))
    by HostName, bin(TimeGenerated, 10m)
| where attempts > 5
```

## False positives

- Legit user fat-fingering a password 5+ times.
- Automated jobs with a stale credential, retrying on a schedule.
- One connection logs multiple lines (`Invalid user` + `Failed password`), so the count overstates
  actual connection attempts - roughly 3 lines per attempt.
- Threshold of 5 with a 10-minute bin is tuning, not a constant. Compare against the host's baseline.

## Notes

`Failed password` alone misses the first probe of a spray; `Invalid user` alone misses real accounts.
Both are required.
