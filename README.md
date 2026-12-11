# Tracking ePHI with Microsoft Purview + sign-in alerting with Microsoft Sentinel

> **Use this when:** a healthcare-adjacent organisation needs to know **where electronic protected health information (ePHI) lives and where it moves** (email, OneDrive, SharePoint, Teams, endpoints), and wants alerts on suspicious sign-ins, without blocking work on day one.
> **Platforms:** Microsoft Purview (Information Protection, DLP, Activity explorer, Content explorer, Compliance Manager), Microsoft Sentinel / Log Analytics, Entra ID sign-in logs; works alongside a third-party EDR  ·  **Effort:** 2–4 weeks incl. simulation  ·  **Risk:** Low in simulation, Medium when enforcing

> [!NOTE]
> **In plain words:** Health information about patients has to be handled carefully. This guide first finds where that information lives and where it travels (email, OneDrive, SharePoint, Teams), watches quietly without blocking anyone, tunes the rules, and only then starts warning or blocking. It also raises alerts on suspicious sign-ins.
>
> **Who it helps:** Healthcare-related organisations.  
> **What you end up with:** A clear view of where sensitive data is, sensible rules, and alerts on risky sign-ins.  
> **Real-world size:** 2–4 weeks, including a watch-only period.

**At a glance**

```mermaid
flowchart LR
  A["Exchange, SharePoint,<br/>OneDrive, Teams"] --> B["Purview sensitive<br/>info types for ePHI"]
  B --> C["DLP policies<br/>test then enforce"]
  C --> D["Alerts"]
  D --> E["Microsoft Sentinel<br/>incidents"]
```

## Contents
- [Repository contents](#repository-contents)
- [1. Overview & scope](#1-overview--scope)
- [2. Review / discovery](#2-review--discovery)
- [3. Planning](#3-planning)
- [4. Deployment / configuration](#4-deployment--configuration)
- [5. Validation & testing](#5-validation--testing)
- [6. Rollback](#6-rollback)
- [7. Findings & exceptions](#7-findings--exceptions)
- [8. Lessons learned](#8-lessons-learned)
- [9. Close-out](#9-close-out)
- [References](#references)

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

### Step 1 — Licence check
```powershell
Connect-MgGraph -Scopes 'Organization.Read.All'
.\scripts\Get-LicenseReadiness.ps1   # licence counts that matter for Purview / Sentinel
```

### Step 2 — Custom sensitive info type for the MRN
Purview → Information protection → Classifiers → Sensitive info types → **Create** → regex for the organisation's MRN format + supporting keywords ("MRN", "medical record") → test against sample files.

### Step 3 — DLP policy in simulation
Portal steps (HIPAA template, rules, simulation → notify → block, endpoint DLP): [`docs/dlp-step-by-step.md`](docs/dlp-step-by-step.md). Or with PowerShell:
```powershell
Connect-IPPSSession -UserPrincipalName admin@contoso.com
.\scripts\New-EphiDlpPolicy.ps1 -IncidentMailbox compliance@contoso.com -CustomMrnSit 'Contoso MRN' -WhatIf
.\scripts\New-EphiDlpPolicy.ps1 -IncidentMailbox compliance@contoso.com -CustomMrnSit 'Contoso MRN'   # Mode defaults to TestWithoutNotifications
```

### Step 4 — Weekly review, tune, then move up a mode
```powershell
# Needs Activity explorer permissions; run after Connect-IPPSSession
.\scripts\Export-EphiActivity.ps1 -Days 7 -Activity DLPRuleMatch -OutFile ephi-dlp-7d.csv
```
Review with the compliance owner, tune false positives, then re-run with `-Mode TestWithNotifications` and later `-Mode Enable`. Endpoint DLP only after devices are onboarded to Purview.

### Step 5 — Sentinel sign-in alerting
Connect the Entra ID connector (sign-in logs) and create scheduled analytics rules from [`kql/`](kql). Tuning notes: [`docs/sentinel-signin-alerting.md`](docs/sentinel-signin-alerting.md).

| Query | Use |
|---|---|
| [`kql/failed-signins-spike.kql`](kql/failed-signins-spike.kql) | Analytics rule: failed sign-in spike per user |
| [`kql/password-spray.kql`](kql/password-spray.kql) | Analytics rule: one IP failing against many accounts |
| [`kql/signin-outside-allowed-countries.kql`](kql/signin-outside-allowed-countries.kql) | Analytics rule: successful sign-in outside the agreed country list |
| [`kql/ephi-dlp-matches.kql`](kql/ephi-dlp-matches.kql) | Hunting / workbook: DLP matches over time |

### Step 6 — Compliance Manager
Add the HIPAA/HITECH (and NIST 800-53) assessments, assign improvement actions and upload evidence. Control-to-evidence mapping: [`docs/framework-mapping.md`](docs/framework-mapping.md).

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

## 9. Close-out
- [ ] Policy list and current mode for each (simulation / notify / enforce)
- [ ] SIT definitions exported (custom MRN pattern and keywords)
- [ ] Weekly review process and owner agreed
- [ ] Sentinel rules with an owner each
- [ ] Compliance Manager assessment status and evidence library location recorded

---

## Symptoms and error messages this guide helps with

If you searched for one of these, you're in the right place:

- **Track ePHI with Microsoft Purview sensitive information types**: HIPAA-related classification.
- **Purview DLP policy in simulation mode before enforcing**: Safe rollout.
- **Activity explorer shows no data**: Auditing and licensing checks.
- **Alert on risky sign-ins with Microsoft Sentinel**: Analytics rule.

## References
**Microsoft Learn: Purview**
- [Learn about DLP](https://learn.microsoft.com/purview/dlp-learn-about-dlp) · [Create and deploy a DLP policy](https://learn.microsoft.com/purview/dlp-create-deploy-policy) · [Simulation mode](https://learn.microsoft.com/purview/dlp-simulation-mode-learn)
- [Create a custom sensitive information type](https://learn.microsoft.com/purview/sit-create-a-custom-sensitive-information-type) · [SIT entity definitions](https://learn.microsoft.com/purview/sit-sensitive-information-type-entity-definitions)
- [Activity explorer](https://learn.microsoft.com/purview/data-classification-activity-explorer) · [Content explorer](https://learn.microsoft.com/purview/data-classification-content-explorer)
- [Endpoint DLP](https://learn.microsoft.com/purview/endpoint-dlp-learn-about) · [Device onboarding](https://learn.microsoft.com/purview/device-onboarding-overview)
- [Compliance Manager](https://learn.microsoft.com/purview/compliance-manager) · [Assessments](https://learn.microsoft.com/purview/compliance-manager-assessments)
- [Connect to Security & Compliance PowerShell](https://learn.microsoft.com/powershell/exchange/connect-to-scc-powershell) · [New-DlpCompliancePolicy](https://learn.microsoft.com/powershell/module/exchangepowershell/new-dlpcompliancepolicy) · [New-DlpComplianceRule](https://learn.microsoft.com/powershell/module/exchangepowershell/new-dlpcompliancerule) · [Export-ActivityExplorerData](https://learn.microsoft.com/powershell/module/exchangepowershell/export-activityexplorerdata)

**Microsoft Learn: Sentinel**
- [Connect Microsoft Entra ID data](https://learn.microsoft.com/azure/sentinel/connect-azure-active-directory)
- [Create scheduled analytics rules](https://learn.microsoft.com/azure/sentinel/create-analytics-rules) · [Hunting](https://learn.microsoft.com/azure/sentinel/hunting)
- [SigninLogs table reference](https://learn.microsoft.com/azure/azure-monitor/reference/tables/signinlogs)
