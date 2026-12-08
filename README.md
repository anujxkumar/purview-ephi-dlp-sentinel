# Tracking ePHI with Microsoft Purview + sign-in alerting with Microsoft Sentinel

> **Use this when:** a healthcare-adjacent organisation needs to know **where electronic protected health information (ePHI) lives and where it moves** (email, OneDrive, SharePoint, Teams, endpoints), and wants alerts on suspicious sign-ins, without blocking work on day one.
> **Platforms:** Microsoft Purview (Information Protection, DLP, Activity explorer, Content explorer, Compliance Manager), Microsoft Sentinel / Log Analytics, Entra ID sign-in logs; works alongside a third-party EDR  ·  **Effort:** 2–4 weeks incl. simulation  ·  **Risk:** Low in simulation, Medium when enforcing

## Repository contents
| Path | What it is |
|---|---|
| [`docs/discovery-and-licensing.md`](docs/discovery-and-licensing.md) | Questions, licence checks, what each Purview feature needs |
| [`docs/dlp-step-by-step.md`](docs/dlp-step-by-step.md) | Sensitive info types, HIPAA template, simulation → notify → block, endpoint DLP |
| [`docs/sentinel-signin-alerting.md`](docs/sentinel-signin-alerting.md) | Connect Entra logs, analytics rules for failed and non-US sign-ins, tuning |
| [`docs/framework-mapping.md`](docs/framework-mapping.md) | HIPAA Security Rule / NIST 800-53 controls → what in this build provides evidence |
| [`kql/`](kql) | Detection and hunting queries |
| [`scripts/New-EphiDlpPolicy.ps1`](scripts/New-EphiDlpPolicy.ps1) | Create the DLP policy + rules in **simulation** with Security & Compliance PowerShell |
| [`scripts/Export-EphiActivity.ps1`](scripts/Export-EphiActivity.ps1) | Export Activity explorer events (DLP matches, labels, file activity) to CSV for review |
| [`scripts/Get-LicenseReadiness.ps1`](scripts/Get-LicenseReadiness.ps1) | Licence counts that matter for Purview/Sentinel (Graph) |

---

## 1. Overview & scope
~~~text
Discover → Classify → Watch (simulation) → Tune → Notify → Enforce
   │          │           │
Content    Sensitive   DLP policy in simulation + Activity explorer
explorer   info types  + Sentinel alerts on sign-in risk
~~~
In scope: Exchange, SharePoint, OneDrive, Teams, (optionally) Windows endpoints; Entra sign-in alerting. Out of scope: replacing the existing EDR (a third-party EDR can stay; don't assume Defender for Endpoint is present).

## 2. Review / discovery
See [`docs/discovery-and-licensing.md`](docs/discovery-and-licensing.md). Key outputs: where ePHI is expected, which identifiers (MRN format, insurance IDs), licences per feature, which EDR is active.

## 3. Planning
| Decision | Choice |
|---|---|
| Start mode | **Simulation** (test without notifications) for 2–4 weeks |
| Detection | Built-in SITs (SSN, ICD-10/ICD-9 codes, DEA number) + a custom SIT for the organisation's MRN format |
| Scope | All Exchange/SharePoint/OneDrive/Teams; endpoints once onboarded |
| Who reviews | Compliance owner + IT, weekly |
| Alerting | Sentinel: failed sign-in spikes, successful sign-ins from outside the allowed countries, password spray |

## 4. Deployment / configuration
1. [`docs/dlp-step-by-step.md`](docs/dlp-step-by-step.md) or [`scripts/New-EphiDlpPolicy.ps1`](scripts/New-EphiDlpPolicy.ps1).
2. [`docs/sentinel-signin-alerting.md`](docs/sentinel-signin-alerting.md) with the queries in [`kql/`](kql).
3. Compliance Manager: add the HIPAA/HITECH (and NIST) assessments, assign improvement actions, upload evidence ([framework-mapping.md](docs/framework-mapping.md)).

## 5. Validation & testing
| Test | Expected |
|---|---|
| Email a test file with fake SSNs + ICD-10 codes externally | DLP match in Activity explorer (simulation: no block) |
| Share a OneDrive file with the same content externally | Match recorded |
| Sign in from a VPN exit in another country (test account) | Sentinel incident |
| 20 wrong passwords on a test account | Failed sign-in alert |

## 6. Rollback
DLP: set the policy to *Off* or back to simulation. Sentinel: disable the analytics rule. Nothing deletes data.

## 7. Findings & exceptions
| # | Finding | Handling |
|---|---|---|
| F1 | The HIPAA DLP template was still in **simulation** mode | Planned: review matches, tune, then turn on notifications before blocking |
| F2 | Purview licences didn't cover every user | Scope policies to licensed users/groups or buy the gap; check with [`Get-LicenseReadiness.ps1`](scripts/Get-LicenseReadiness.ps1) |
| F3 | Active EDR was third-party, not Defender for Endpoint | Endpoint DLP needs devices onboarded to Purview; plan that separately |
| F4 | Compliance Manager score rose once evidence was uploaded against improvement actions | Keep evidence in one library; review quarterly |

## 8. Lessons learned
1. Simulation first: the first week of matches is mostly false positives from test data and templates.
2. A **custom SIT for the MRN** finds far more real ePHI than generic patterns.
3. Don't assume the security stack: ask which EDR is active before designing endpoint controls.
4. Sign-in alerts are only useful with an **allowed-countries** list agreed with the business.

## 9. Handover
Policy list and modes, SIT definitions, weekly review process, Sentinel rules + owners, Compliance Manager assessment status, evidence library location.
