# Country change in a short window (SigninLogs)

Two successful sign-ins from different countries inside an hour. Proxy for impossible travel where
geo coordinates aren't available.

```kusto
SigninLogs
| where ResultType == 0
| extend country = Location
| where isnotempty(country)
| project TimeGenerated, UserPrincipalName, IPAddress, country
| order by UserPrincipalName asc, TimeGenerated asc
| serialize
| extend prevUser = prev(UserPrincipalName), prevCountry = prev(country), prevTime = prev(TimeGenerated)
| where prevUser == UserPrincipalName and prevCountry != country
| extend mins = datetime_diff('minute', TimeGenerated, prevTime)
| where mins < 60
| project TimeGenerated, UserPrincipalName, prevCountry, country, mins, IPAddress
```

## False positives

- VPN use, which is the dominant cause and exactly how this was tested.
- Mobile carrier routing through another country at a border.
- Corporate proxy or cloud browser with egress elsewhere.
- Apple iCloud Private Relay.

## Tuning notes

This table has no geo coordinates - `Location` is a country string only - so distance and implied speed
cannot be computed. To harden it: require both sign-ins to come from different ASNs, exclude known VPN
ranges, or scope to privileged accounts. Without that, expect near-constant hits from any VPN user.

## Status

Validated against a live US-to-NL pair eleven minutes apart.
