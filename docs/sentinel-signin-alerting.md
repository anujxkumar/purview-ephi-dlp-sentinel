# Sentinel: sign-in alerting

## 1. Workspace and connector
1. Log Analytics workspace (region per data-residency requirement) → **Microsoft Sentinel** → Add.
2. **Content hub → Microsoft Entra ID** solution → install → connector page → tick **Sign-in logs**, **Non-interactive sign-in logs** (optional, high volume), **Audit logs** → Apply. (Needs Security Administrator + Entra P1.)
3. Wait for data: `SigninLogs | take 10`.

## 2. Analytics rules (Analytics → Create → Scheduled query rule)
| Rule | Query | Schedule | Threshold |
|---|---|---|---|
| Failed sign-in spike per user | [`kql/failed-signins-spike.kql`](../kql/failed-signins-spike.kql) | Every 15 min, look back 1 h | > 0 results |
| Successful sign-in outside allowed countries | [`kql/signin-outside-allowed-countries.kql`](../kql/signin-outside-allowed-countries.kql) | Every 15 min, look back 1 h | > 0 |
| Password spray (many users, one IP) | [`kql/password-spray.kql`](../kql/password-spray.kql) | Every 30 min, look back 1 h | > 0 |

Entity mapping: Account → UserPrincipalName; IP → IPAddress. Group alerts into incidents by account.

## 3. Tuning
- Exclude break-glass and service accounts carefully (alert on them separately instead).
- Keep the **allowed countries** in a watchlist (`AllowedCountries`, SearchKey = country code) so the business can update it without editing the rule.
- Review incidents weekly for the first month; close false positives with a reason.

## 4. Third-party EDR
If the EDR has a Sentinel connector, ingest its alerts too, so identity and endpoint events can be correlated in one incident queue.
