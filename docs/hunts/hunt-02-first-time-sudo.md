
## Query

```kusto
Syslog
| where SyslogMessage has "COMMAND="
| extend u = extract(@"^(\S+) :", 1, SyslogMessage)
| summarize firstSeen = min(TimeGenerated), uses = count(),
            cmds = make_set(extract(@"COMMAND=(.+)$", 1, SyslogMessage), 3) by u, HostName
| order by firstSeen desc
```

## Result

`testuser` first, five invocations (`id`, `true`, `whoami`), immediately above the admin account.
A third row has an empty `u` with a single `mdatp config proxy reset`.

## Verdict

Method holds - the new sudo-capable account surfaced above the baseline, and the command set is
visible without further querying.

## Limitations

- The empty-`u` row is the Defender agent running as root with no `user :` prefix. Non-interactive
  execution is invisible to this extract and needs a separate branch.
- 24-hour window again means "first seen in window", not first ever.
- `make_set` capped at three commands truncates anything chatty.
