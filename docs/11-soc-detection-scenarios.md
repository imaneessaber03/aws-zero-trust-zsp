\# Security Monitoring and SOC Detection Scenarios



\## 1. Overview



This document defines the security monitoring, detection, alerting, and incident response strategy for the AWS Zero Trust and Zero Standing Privilege laboratory.



The architecture incorporates lightweight Cloud SOC capabilities and controlled security automation without deploying a full enterprise SIEM or SOAR platform.



\## 2. Security Monitoring Objectives



\- Detect unauthorized privileged access attempts.

\- Monitor sensitive IAM operations.

\- Identify suspicious configuration changes.

\- Detect violations of least privilege policies.

\- Monitor JIT access activities.

\- Generate security notifications.

\- Support incident investigation and controlled response automation.



\## 3. Monitoring Architecture



```mermaid

flowchart TD

&#x20;   AWS\["AWS API Activities"]

&#x20;   CT\["AWS CloudTrail"]

&#x20;   EB\["Amazon EventBridge"]

&#x20;   LAMBDA\["Lambda Security Detection"]

&#x20;   SNS\["Amazon SNS"]

&#x20;   EMAIL\["Email Security Alerts"]

&#x20;   SOC\["SOC Analyst"]

&#x20;   RESPONSE\["Controlled Response Automation"]

&#x20;   REV\["JIT Session Revocation"]



&#x20;   AWS --> CT

&#x20;   CT --> EB

&#x20;   EB --> LAMBDA

&#x20;   LAMBDA --> SNS

&#x20;   SNS --> EMAIL

&#x20;   EMAIL --> SOC

&#x20;   SOC --> RESPONSE

&#x20;   RESPONSE --> REV

&#x20;   SOC -->|Investigation| CT

```



The architecture represents the proposed monitoring workflow and remains subject to AWS service availability and configuration requirements.



\## 4. Alert Severity Classification



| Severity | Description |

|---|---|

| Critical | Potential compromise of privileged access or essential security controls |

| High | Sensitive activity requiring priority investigation |

| Medium | Suspicious activity requiring contextual analysis |

| Low | Minor security deviation |

| Informational | Expected security-relevant activity |



\## 5. Detection Rules



| Rule ID | Detection Scenario | AWS Event | Severity |

|---|---|---|---|

| SOC-01 | Unauthorized privileged role assumption | AssumeRole | Critical |

| SOC-02 | Unauthorized administrative policy attachment | AttachRolePolicy, PutRolePolicy | Critical |

| SOC-03 | Unauthorized permission boundary removal | DeleteRolePermissionsBoundary | Critical |

| SOC-04 | Permanent access key creation | CreateAccessKey | High |

| SOC-05 | Suspicious IAM trust policy modification | UpdateAssumeRolePolicy | High |

| SOC-06 | Suspicious S3 access policy modification | PutBucketPolicy, DeletePublicAccessBlock | High |

| SOC-07 | CloudTrail monitoring disruption | StopLogging, DeleteTrail | Critical |

| SOC-08 | Repeated authorization failures | Supported authorization error events | Medium |

| SOC-09 | Unauthorized JIT broker modification | UpdateFunctionCode, UpdateFunctionConfiguration | Critical |

| SOC-10 | Approved temporary privileged access | AssumeRole correlated with JIT approval | Informational |



\## 6. Threat Model Mapping



| Detection Rule | Related STRIDE Threat |

|---|---|

| SOC-01 | E01 |

| SOC-02 | T01, E01 |

| SOC-03 | E02 |

| SOC-04 | S01, I02 |

| SOC-05 | S01, E01 |

| SOC-06 | I01 |

| SOC-07 | D02 |

| SOC-08 | S01, E01 |

| SOC-09 | T02, E01 |

| SOC-10 | R01, R02 |



\## 7. Event Processing Requirements



The detection component must evaluate available event attributes, including:



\- Event name.

\- Event source.

\- Event timestamp.

\- Requesting identity.

\- Session issuer.

\- Source IP address, when available.

\- Target resource.

\- Authorization result.

\- Error code.

\- Relevant JIT request identifier, when available.



Sensitive API operations must be evaluated in context.



Authorized infrastructure deployment activities must be distinguished from unexpected security-sensitive changes.



Repeated authorization failure detection requires stateful event aggregation.



JIT approval validation requires correlation with trusted application-level approval records.



\## 8. Security Notification Format



Security notifications should contain:



\- Alert identifier.

\- Detection rule identifier.

\- Severity level.

\- Event timestamp.

\- Event name.

\- Affected identity.

\- Affected resource.

\- Authorization result.

\- Incident description.

\- Recommended investigation action.



Temporary credentials, session tokens, secrets, and unnecessary sensitive information must not be included in notifications.



\## 9. Incident Response Workflow



The proposed incident response workflow consists of:



1\. Security event detection.

2\. Event validation and triage.

3\. Severity classification.

4\. Security notification.

5\. Controlled containment.

6\. Incident investigation.

7\. Recovery verification.

8\. Incident documentation.



\## 10. Automated Response Strategy



Controlled response automation may include:



\- Security notification generation.

\- JIT access request rejection.

\- Prevention of additional privileged credential issuance.

\- Scheduled access expiration handling.

\- Early revocation of eligible privileged sessions.



Early revocation must be validated before automated execution.



Shared-role revocation may affect multiple sessions and must not be applied indiscriminately.



The existing AccountFullAccessRole must not be modified or revoked by laboratory automation.



\## 11. Monitoring Security Requirements



\- Dedicated monitoring execution roles.

\- Least privilege permissions.

\- Restricted SNS publishing permissions.

\- Protected monitoring configurations.

\- Restricted Lambda modification permissions.

\- Controlled access to audit records.

\- Protection against unauthorized monitoring disruption.



\## 12. Monitoring Coverage and Limitations



\- CloudTrail Event History provides access to supported management events.

\- Event History alone does not provide the complete event-driven monitoring architecture.

\- CloudTrail trail configuration and EventBridge integration must be evaluated before deployment.

\- S3 object-level activity monitoring requires separate data event configuration.

\- Some IAM events require monitoring in the appropriate AWS region for global service events.

\- Repeated event detection requires a stateful aggregation mechanism.

\- Email delivery depends on SNS subscription confirmation and service availability.

\- Independent SOC analyst activity is simulated in the single-owner laboratory.

\- The solution does not represent a complete production SOC or SIEM platform.



\## 13. Cost and Deployment Constraints



All monitoring components must be evaluated against AWS Free Plan service availability and pricing.



CloudTrail, EventBridge, Lambda, SNS, log storage, and any additional state storage must be reviewed before provisioning.



Monitoring costs must remain controlled through minimal event volume and limited laboratory resources.



No paid-only features may be enabled without prior review.



\## 14. Security Validation



The validation phase must demonstrate:



\- Detection of unauthorized privileged role assumption.

\- Detection of selected sensitive IAM operations.

\- Successful security notification delivery.

\- Correct alert severity classification.

\- Distinction between authorized and unauthorized activities.

\- Protection of monitoring configurations.

\- Controlled privileged session revocation, where supported.



All results must be documented with sanitized security evidence.

