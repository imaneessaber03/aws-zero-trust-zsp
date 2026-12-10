\# Initial Security Risk Assessment



\## 1. Objective



Identify preliminary identity and access management risks in the existing AWS environment and define potential mitigation strategies based on Zero Trust and Zero Standing Privilege principles.



\## 2. Scope



The assessment focuses on:



\- Privileged identities.

\- IAM permissions.

\- Trust relationships.

\- Temporary credentials.

\- Session duration.

\- Privilege elevation.

\- Session revocation.

\- Security monitoring.



\## 3. Risk Rating Methodology



Risks are classified using preliminary qualitative severity levels.



| Severity | Description |

|---|---|

| High | Potentially significant compromise of privileged access or cloud resources |

| Medium | Security weakness that may increase exposure or incident impact |

| Low | Limited security impact or improvement opportunity |



These ratings are preliminary and will be refined during threat modeling.



\## 4. Risk Register



| ID | Risk | Severity | Proposed Mitigation |

|---|---|---|---|

| R01 | Excessive administrative permissions | High | Least privilege IAM policies |

| R02 | Long maximum privileged session duration | Medium | Short-lived STS sessions |

| R03 | Missing permissions boundary | Medium | Dedicated role permissions boundaries |

| R04 | Standing administrative entitlement without demonstrated JIT approval | High | Controlled JIT privilege elevation |

| R05 | No demonstrated automated session revocation | Medium | Event-driven revocation mechanism |

| R06 | Broad authorization surface | High | Granular resource and action restrictions |

| R07 | No demonstrated custom security monitoring | Medium | CloudTrail and security alerting |

| R08 | Intermittent connectivity to cloud endpoints | Medium | Network troubleshooting and deployment validation |



\## 5. Preliminary Threat Scenarios



\### T01 — Privileged Session Compromise



An unauthorized party obtains access to an active administrative session.



Potential impact:



\- Unauthorized resource access.

\- IAM configuration changes.

\- Resource deletion.

\- Security control modification.



Proposed mitigation:



\- Short-lived privileged sessions.

\- Least privilege.

\- Controlled privilege elevation.

\- Security monitoring and incident response.



\### T02 — Excessive Permissions



A legitimate identity performs actions beyond its operational requirements.



Proposed mitigation:



\- Dedicated developer and auditor roles.

\- Granular IAM policies.

\- Permissions boundaries.

\- Explicit restrictions on sensitive operations.



\### T03 — Uncontrolled Privilege Elevation



An identity obtains elevated privileges without an appropriate approval process.



Proposed mitigation:



\- Just-in-Time access requests.

\- Approval workflow.

\- Restricted role assumption.

\- Access expiration.

\- Audit logging.



\### T04 — Delayed Privilege Revocation



A privileged session remains usable after access is no longer required.



Proposed mitigation:



\- Short STS session duration.

\- Automated access expiration.

\- Emergency session revocation.

\- Event-driven security automation.



\## 6. Proposed Security Architecture



The target laboratory architecture will explore:



\- Zero Trust access controls.

\- Least privilege IAM roles.

\- Permissions boundaries.

\- Just-in-Time privileged access.

\- Temporary STS sessions.

\- EventBridge and Lambda automation.

\- CloudTrail security monitoring.

\- Email security notifications.

\- Terraform Infrastructure as Code.



All proposed services and mechanisms must be validated against AWS Free Plan restrictions before deployment.



\## 7. Security Constraints



\- Preserve the existing administrative role.

\- Avoid permanent access keys.

\- Avoid unauthorized paid plan upgrades.

\- Protect sensitive credentials and identity information.

\- Review Terraform plans before deployment.

\- Remove unnecessary laboratory resources after testing.

\- Maintain a progressive GitHub development history.



\## 8. Next Phase



Phase 2 will define the target architecture, trust boundaries, identity profiles, threat model and security requirements.



The proposed mitigations are design objectives and have not yet been implemented or validated.

