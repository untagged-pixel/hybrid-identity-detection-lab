# Build notes

Chronological, symptom -> cause -> fix. Written as it happened.

## 1. Guest filesystem writes failing

**Symptom:** wget reported saving ~46 KB, then ls said no such file. curl wrote 0 bytes. sudo wget to /tmp returned Permission denied as root, while df -h showed 5.9 GB free.

**Cause:** 25 GB virtual disk with a 12 GB LV. Not host exhaustion - the host had 866 GB free.

**Fix:** destroyed the VM, rebuilt with a 40 GB disk. Same commands succeeded immediately.

**Lesson:** disk too small presents as permission and I/O errors, not as an obvious "full" message.

## 2. Arc onboarding failed with AADSTS700016

**Symptom:** azcmagent connect returned "Application with identifier ... was not found in the directory".

**Cause:** the --service-principal-id was given the Secret ID from the Certificates & secrets page, not the Application (client) ID.

**Fix:** copied the Application (client) ID from Overview.

**Lesson:** both are GUIDs on the same page. Overview, top field.

## 3. Policy remediation task greyed out

**Symptom:** Create remediation task disabled on a DeployIfNotExists assignment.

**Cause:** no managed identity on the assignment. DeployIfNotExists remediation requires one.

**Fix:** Edit assignment -> Managed Identity -> System assigned -> Save, with Log Analytics Contributor and Monitoring Metrics Contributor scoped to the workspace and subscription.

## 4. Remediation task failed

**Symptom:** "Create or Update Microsoft Policy remediations" failed.

**Cause:** Microsoft.PolicyInsights resource provider was not registered on the subscription.

**Fix:** registered it, then set the subscription diagnostic setting manually to unblock collection.

**Lesson:** a policy assignment is not a deployed configuration. Remediation is a separate object with its own prerequisites.

## 5. Guest az login blocked, 530035

**Symptom:** sign-in failed with "Device state: Unregistered" when signing in to Azure CLI as a guest.

**Cause:** tenant Security Defaults on, and the guest identity had no MFA registered.

**Fix:** Security Defaults disabled (no CA policies exist), MFA registered to the guest identity.

**Lesson:** Security Defaults blocks guests in ways that look like Conditional Access.

## 6. Logs Ingestion API POST returned HTTP 000

**Symptom:** curl: (6) Could not resolve host.

**Cause:** the DCE hostname was mistyped - the "r" in dce-lab-rkos was dropped.

**Fix:** pulled the endpoint authoritatively: az rest -m get .../dataCollectionEndpoints/dce-lab --query properties.logsIngestion.endpoint

**Lesson:** never retype a generated hostname. Query the resource.

## 7. MDE extension via CLI failed twice

**Symptom:** HCRP400 - first "Protected Settings did not decoded", then "Unable to retrieve or process onboarding script". `mdatp onboarding` is also not a subcommand in build 101.26102.0001.

**Cause:** the extension needs `defenderForEndpointOnboardingScript` in protected settings, which auto-provisioning supplies and the CLI does not. The portal's Linux package contains only `mdatp_onboard.json`.

**Fix:** installed the mdatp package, then wrote the JSON to /etc/opt/microsoft/mdatp/mdatp_onboard.json - the path the onboarding script writes to. `mdatp health` reported licensed and healthy immediately.

**Lesson:** onboarding state is the presence of that file. The script is a wrapper around it.

## 8. Analytics rule query silently truncated on save

**Symptom:** the rule saved and showed Enabled, but never produced an incident. The query box held only
the first line, ending mid-string at `("Failed password","`.

**Cause:** a long single-line paste into the rule editor was clipped. Nothing warned — the rule
validated, saved, and then failed every run.

**Fix:** rewrote the query in the box directly and confirmed by reading it back after saving.

**Lesson:** a broken rule fails quietly. Verify by watching it produce an incident, and re-read the
saved query rather than trusting the editor.

## 9. Entity extraction returned empty strings

**Symptom:** the `users` column came back as `[""]` in the alert results and no Account entity was
mapped, while the alert fired correctly.

**Cause:** the regex was anchored on `for `, but the matched messages begin `Invalid user`. `extract`
returns an empty string rather than null, so `make_set` collected blank values and the rule looked
like it worked.

**Fix:** matched both shapes with `(?:Invalid user |for invalid user |for )`, added a source-IP
extract, and filtered `Connection closed by invalid user` to stop double-counting.

**Lesson:** verify entity mapping against real output, not the alert count. Empty strings pass
silently all the way to the incident.

## 10. Playbook comment never fires (unresolved)

**Symptom:** playbook built and saved, automation rule created from the analytics rule's Automated
response tab, playbook permissions granted on lab-rg. Six fresh attempts produced an incident, but no
comment was posted to it.

**Cause:** not established. The automation rule's existence and Enabled state were never confirmed
after Apply, so the failure is unverified rather than explained.

**Lesson:** confirm an automation rule exists and is enabled immediately after creating it, the same
way a saved query has to be read back. A successful Apply toast is not evidence the object was created.

**Status:** unresolved, deliberately not debugged further in-session.

## 11. Entra ID connector not delivering SigninLogs (unresolved)

**Symptom:** Microsoft Entra ID connector connected with SigninLogs, AuditLogs and Non-Interactive
Sign-In Log ticked, prerequisites green. `SigninLogs` resolves as a table but returns zero rows over
24 hours and 7 days.

**Cause:** not established. Entra ID P2 trial was activated during the same session, so licence
propagation or a first-export delay is plausible; both untested.

**Status:** unresolved. First task next session is `SigninLogs | take 5` again before any other work.

## 12. Entra ID connector never applied (resolved)

**Symptom:** after the first Apply, status stayed Disconnected, Last Log Received `--`, zero rows.
SigninLogs resolved as a table but never populated.

**Cause:** the Apply silently failed on the P1/P2 licence prompt. After the P2 trial activated,
Apply Changes was greyed until an additional log type was ticked.

**Fix:** activated the P2 trial, ticked Service Principal Sign-In Logs, applied. Status went Connected
and SigninLogs populated within minutes.

**Lesson:** a "Connected" prerequisite list is not a connection. Read the status bar.

## 13. Playbook trigger fires but creates no run (unresolved)

**Symptom:** automation rule exists, Enabled, correct condition and action. Playbook Enabled, 1 trigger,
1 action. The Sentinel trigger reports "Successfully ran the trigger", but run history shows zero runs
and 0 successful / 0 failed over 24 hours.

**Cause:** not established. Rule and playbook both verified present, so the break is between trigger
invocation and workflow instantiation.

**Lesson:** "did the object get created" and "does it execute" are separate checks. The first is
answered; the second is not.

**Status:** unresolved, deliberately bounded to one lookup.

## 14. Sentinel Graph onboarding never completes (unresolved)

**Symptom:** Advanced hunting -> New graph -> "Onboard to Sentinel Graph". "Onboard now" redirects to
Settings > Sentinel > SIEM workspaces, where lab-law already shows Connected and Primary. Returning to
the graph tab shows the same prompt. Three attempts, five-minute wait on the last.

**Cause:** not established. The workspace is connected, so the redirect target is satisfied but the
provisioning step never fires.

**Status:** unresolved, parked. Milestone 5's graph item is blocked on it.

## 15. Playbook configured correctly but never executes (parked)

**Ruled out, in order:** automation rule disabled, playbook unselected from the action, connection
unauthorised, missing Sentinel Automation permission. All four verified good - the rule is Enabled with
playbook-comment selected, the azuresentinel connection is Connected, and Azure Security Insights holds
Sentinel Automation Contributor on lab-rg.

**Symptom:** trigger reports success, run history stays at zero. No run, no error.

**Status:** parked. Config is correct and evidenced; execution is not. A stale webhook callback is the
untested hypothesis. Not chased further because the exam tests configuration, not Microsoft's plumbing.

**Why it stays in the repo:** a homebrew tenant not executing something is a finding worth recording,
not a thing to hide.

## 13 - RESOLVED

Not a defect. Case 7 was created and the playbook commented 4 minutes later. The original conclusion was
drawn on too short a window: Sentinel incident creation and automation both lag well past the rule's
run interval. "No run recorded" meant "not yet", not "never".

**Lesson:** latency in this product is long enough to look like failure. Check twice before concluding.

## 15 - RESOLVED

Same cause as 13. The playbook executes; the comment landed on Case 7. Rule, playbook, connection and
permission were all correct throughout.
