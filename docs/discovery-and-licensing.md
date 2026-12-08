# Discovery and licensing

## Questions
| Question | Why |
|---|---|
| Where is ePHI expected (mailboxes, sites, shares, apps)? | Scope + Content explorer focus |
| Identifiers used: MRN format, insurance member ID, SSN? | Custom SITs |
| Who may send ePHI externally, to whom (payers, partners)? | DLP exceptions (domains, groups) |
| Which EDR is active on endpoints? | Endpoint DLP onboarding path |
| Countries staff sign in from? Travel? | Sentinel allowed-countries list |
| Retention requirements (HIPAA documentation: 6 years) | Retention policies / labels |
| Existing labels / encryption? | Avoid conflicts |

## Licences (check current Microsoft service descriptions)
| Feature | Typically needs |
|---|---|
| DLP for Exchange/SharePoint/OneDrive | Microsoft 365 E3 / Office 365 E3 level |
| Teams chat DLP, Endpoint DLP, deeper Activity explorer, auto-labeling | E5 Compliance / Purview suite |
| Conditional Access, sign-in logs to Sentinel | Entra ID P1 (P2 for risk-based) |
| Sentinel | Pay-as-you-go ingestion (Entra sign-in logs are billable) |

Run [`scripts/Get-LicenseReadiness.ps1`](../scripts/Get-LicenseReadiness.ps1) to see assigned vs available for the relevant SKUs.
