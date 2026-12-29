# Entity graph - from incident Case 7

Milestone 5 asks for a hunting graph. Sentinel Graph never provisioned (see build note 14), so this uses
the incident graph the entity mapping produced instead.

## What it shows

`[nosuchuser]` -> `lab-ubuntu`, built from the Account and Device entity mappings on the brute-force
rule. Three assets, one alert.

## Why it is useful

It answers the first triage question - which account, which host, in one view - without a query. It
also shows the entity mapping is producing real relationships, not just alert columns.

## What a real hunting graph would add

Sentinel Graph queries across the data lake for multi-hop relationships (account -> host -> IP -> other
hosts) without pre-defined mappings. The incident graph only shows what one rule mapped.

## To enable the real thing

Sentinel Graph requires the data lake tier on the workspace, which is not enabled here. That is a
cost decision, not a technical block.
