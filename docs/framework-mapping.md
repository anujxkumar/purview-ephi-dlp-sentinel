# Framework mapping (evidence pointers)

| Requirement | HIPAA Security Rule | NIST SP 800-53 Rev. 5 | Evidence from this build |
|---|---|---|---|
| Know where ePHI is | 164.308(a)(1)(ii)(A) risk analysis | RA-3, CM-8 | Content explorer exports; data classification report |
| Monitor information system activity | 164.308(a)(1)(ii)(D) | AU-6, SI-4 | Activity explorer exports; DLP incident reports; Sentinel incidents |
| Transmission security | 164.312(e)(1) | SC-8 | DLP rules on external sharing/email; TLS/encryption settings |
| Access control / unique user ID | 164.312(a)(1) | AC-2, IA-2 | Entra sign-in logs; MFA / Conditional Access reports |
| Audit controls | 164.312(b) | AU-2, AU-12 | Unified audit log on; Sentinel retention settings |
| Security incident procedures | 164.308(a)(6) | IR-4, IR-6 | Sentinel incident workflow; DLP incident mailbox |
| Documentation retention (6 years) | 164.316(b)(2) | AU-11 | Retention policy on the evidence library |

Upload these as evidence against Compliance Manager improvement actions and record the date.
