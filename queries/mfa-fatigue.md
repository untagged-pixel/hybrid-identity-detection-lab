# MFA fatigue (SigninLogs)

MFA prompts repeatedly denied or timed out for one user, clustered.

```kusto
SigninLogs
| where ResultType != 0
| where toint(Status.errorCode) in (50074, 500121)
| summarize denials = count(), apps = make_set(AppDisplayName), ips = make_set(IPAddress)
    by UserPrincipalName, bin(TimeGenerated, 30m)
| where denials > 5
```

## False positives

- User away from their phone, letting prompts time out.
- A legacy client retrying an interactive flow on a schedule.
- 50074 is "MFA required", not a denial - it fires on the first prompt of any session, so a low
  threshold triggers on normal logins.
- Threshold and window are untuned against a baseline.

## Notes

`Status` is dynamic; `errorCode` must be cast with `toint()` or the comparison fails with SEM0024.

## Status

Validated against a live 50074 event: user, denial count, app and IP all populated. Threshold still
untuned - 1 denial, so `> 5` has not yet been exercised.
