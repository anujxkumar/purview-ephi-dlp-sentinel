# DLP step by step

## 1. Custom sensitive info type for the MRN (if any)
Purview portal → **Information protection → Classifiers → Sensitive info types → Create**
- Primary element: **regular expression** for the MRN format
- Supporting elements: keyword list ("MRN", "medical record", "patient ID") within 300 characters
- Confidence levels: High = regex + keyword; Medium = regex only
- **Test** with a sample document before using it in a policy.

## 2. DLP policy (simulation)
Purview → **Data loss prevention → Policies → Create policy**
1. Template: **Medical and health → U.S. Health Insurance Act (HIPAA) Enhanced** (or Custom).
2. Admin units: none (full directory) unless scoped.
3. Locations: Exchange, SharePoint, OneDrive, Teams chat and channel, (Devices later).
4. Rules: add the custom MRN SIT; keep a low-volume (1–9) and a high-volume (10+) rule.
   - Low volume: policy tip + incident report to the compliance mailbox
   - High volume: same + (later) block external sharing with override
5. **Mode: Run the policy in simulation mode** (optionally show policy tips while in simulation).
6. Submit. Simulation results appear within hours; full coverage can take longer.

Or run [`scripts/New-EphiDlpPolicy.ps1`](../scripts/New-EphiDlpPolicy.ps1).

## 3. Review weekly
- **DLP → Policies → policy → Simulation overview**: matches per location, top files.
- **Activity explorer**: filter *Activity = DLP rule matched*; export with [`Export-EphiActivity.ps1`](../scripts/Export-EphiActivity.ps1).
- **Content explorer**: SIT → locations holding most items.
- Tune: raise instance counts, add exceptions for approved partner domains, fix SIT patterns.

## 4. Turn on (staged)
1. Test with notifications (policy tips) for 1–2 weeks → user feedback.
2. Turn on **block with override** for external sharing on the high-volume rule.
3. Endpoint DLP after devices are onboarded (Settings → Device onboarding) and a pilot group is tested.
