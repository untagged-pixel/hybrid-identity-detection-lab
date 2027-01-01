# Incident: EICAR test file detected and quarantined

**Alert:** 'EICAR_Test_File' malware was prevented
**Severity:** Informational · **Source:** Antivirus (MDE) · **Device:** lab-ubuntu
**Evidence:** [alert timeline](../evidence/alert-eicar-timeline.md)

**Telemetry source:** the Defender for Endpoint agent on lab-ubuntu. The Syslog DCR collects auth, authpriv and daemon only, so it never sees file writes — nothing in the syslog path would have caught this.

## Triage

Opened the device timeline. Parent chain read bottom-up: `sshd` (9274) → `bash` (9275) → `bash`
(9897) → `curl` fetching `https://secure.eicar.org/eicar.com` to `/tmp`. File interaction recorded,
SHA1 `3395856c…`, verdict `Virus:DOS/EICAR_Test_File`, auto-quarantined.

Second detection at 08:53:22 from `cat`, different SHA1 (`cf8bd9df…`) — the heredoc-created file,
differing by a trailing newline. Same verdict, also quarantined.

## Verdict

True positive, determination **Security testing**. Expected: EICAR is the standard AV test string.

## Action

None required. Both copies quarantined by RTP before execution. Alert resolved with note.

## Root cause

Not an incident — a deliberate control test. Value is in confirming RTP fires on write, that EDR
records the full process tree, and that quarantine precedes any execution.

## Gap found

The hash changed between the two detections while the verdict held. Verdict is content-based, not
hash-based — worth remembering when triaging polymorphic malware.
