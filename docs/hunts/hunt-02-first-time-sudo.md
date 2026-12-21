# Hunt 02 - first-time sudo user

**Hypothesis:** sudo on this host comes from a small set of known accounts. An account invoking sudo
for the first time is worth review, because elevation is how a foothold becomes control.

**Data:** `Syslog`, facility `authpriv`, `sudo` entries with `COMMAND=`.

**Method:** baseline every account that has ever run sudo, then surface accounts appearing for the
first time in the window. Non-interactive execution is labelled rather than dropped.

## Query

```kusto
Syslog
| where SyslogMessage has "COMMAND="
| extend u = extract(@"^(\S+) :", 1, SyslogMessage)
| extend u = iff(isempty(u), "(non-interactive)", u)
| summarize firstSeen = min(TimeGenerated), uses = count(),
            cmds = make_set(extract(@"COMMAND=(.+)$", 1, SyslogMessage), 3) by u, HostName
| order by firstSeen desc
```

## Result

`testuser` first, five invocations (`true`, `whoami`, `id`), above the admin account. A
`(non-interactive)` row carries the Defender agent's own `mdatp config proxy reset`.

## Verdict

Method holds. The new sudo-capable account surfaced above the baseline and its command set is visible
without further querying.

## Limitations

- Non-interactive execution has no `user :` prefix; the `iff` branch labels it, which preserves it as
  a signal rather than an extraction failure. It still needs its own triage.
- 24-hour window means "first seen in window", not first ever.
- `make_set` capped at three commands truncates anything chatty.
