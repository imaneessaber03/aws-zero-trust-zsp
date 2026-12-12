\# STRIDE Threat Modeling and Risk Assessment



\## 1. Overview



This document applies the STRIDE threat modeling methodology to the AWS Zero Trust and Zero Standing Privilege laboratory architecture.



The objective is to identify potential security threats, evaluate their severity, and define appropriate mitigation and detection mechanisms before infrastructure deployment.



\## 2. STRIDE Methodology



| Category | Description | Security Property |

|---|---|---|

| Spoofing | Identity impersonation | Authentication |

| Tampering | Unauthorized modification | Integrity |

| Repudiation | Denial of performed actions | Accountability |

| Information Disclosure | Unauthorized information exposure | Confidentiality |

| Denial of Service | Disruption of service availability | Availability |

| Elevation of Privilege | Unauthorized privilege acquisition | Authorization |



\## 3. Threat Register



| ID | Category | Threat | Target Asset | Proposed Mitigation |

|---|---|---|---|---|

| S01 | Spoofing | Builder ID account compromise | AWS identity | MFA |

| S02 | Spoofing | Temporary credential theft | AWS STS | Short sessions and credential protection |

| T01 | Tampering | Unauthorized IAM policy modification | IAM policies | Restricted permissions |

| T02 | Tampering | JIT approval manipulation | JIT workflow | Trusted broker and approval validation |

| R01 | Repudiation | Denial of privileged actions | Audit records | CloudTrail and session identification |

| R02 | Repudiation | Missing approval evidence | JIT requests | Request and approval logging |

| I01 | Information Disclosure | Public bucket exposure | Amazon S3 | Block Public Access |

| I02 | Information Disclosure | Credential exposure in repository | GitHub | Sensitive file exclusion and commit review |

| D01 | Denial of Service | Excessive JIT requests | Lambda JIT broker | Request validation and rate limiting |

| D02 | Denial of Service | Monitoring disruption | Security monitoring | Restricted configuration permissions |

| E01 | Elevation of Privilege | Direct privileged role assumption | IAM and STS | Restricted trust policies |

| E02 | Elevation of Privilege | Permission boundary removal | IAM boundaries | Explicit authorization restrictions |

| E03 | Elevation of Privilege | Unauthorized self-approval | JIT approval workflow | Separation of duties |



\## 4. Risk Assessment Methodology



Risk Score = Likelihood x Impact



Likelihood and impact are evaluated using a three-level scale:



\- 1: Low.

\- 2: Medium.

\- 3: High.



Risk classification:



\- Score 1–2: Low.

\- Score 3–4: Medium.

\- Score 6–9: High.



\## 5. Inherent Risk Assessment



| Threat ID | Likelihood | Impact | Risk Score | Risk Level |

|---|---:|---:|---:|---|

| S01 | 2 | 3 | 6 | High |

| S02 | 2 | 3 | 6 | High |

| T01 | 2 | 3 | 6 | High |

| T02 | 2 | 3 | 6 | High |

| R01 | 2 | 2 | 4 | Medium |

| R02 | 2 | 2 | 4 | Medium |

| I01 | 2 | 3 | 6 | High |

| I02 | 2 | 3 | 6 | High |

| D01 | 1 | 2 | 2 | Low |

| D02 | 2 | 3 | 6 | High |

| E01 | 3 | 3 | 9 | High |

| E02 | 2 | 3 | 6 | High |

| E03 | 2 | 3 | 6 | High |



\## 6. Risk Distribution



\- Total identified threats: 13.

\- High risks: 10.

\- Medium risks: 2.

\- Low risks: 1.



Unauthorized privileged role assumption is considered the highest-priority threat because it could undermine the primary Zero Standing Privilege security objective.



These scores represent preliminary design estimates rather than measured attack probabilities.



\## 7. Security Detection Opportunities



The monitoring architecture will evaluate selected AWS API events, including:



\- AssumeRole.

\- AttachRolePolicy.

\- PutRolePolicy.

\- DeleteRolePermissionsBoundary.

\- PutBucketPolicy.

\- DeletePublicAccessBlock.

\- StopLogging.

\- DeleteTrail.



Detection logic must evaluate event context, identity, authorization status, and affected resources.



Sensitive API activity does not automatically indicate malicious behavior.



\## 8. Risk Treatment Strategy



The proposed risk treatment strategy includes:



\- Strong authentication.

\- Least privilege enforcement.

\- Restricted IAM trust relationships.

\- Permission boundaries.

\- Temporary privileged sessions.

\- JIT request and approval validation.

\- Protection of audit records.

\- Security monitoring and automated alerts.

\- Protection of local credentials and Terraform state.



\## 9. Residual Risks and Limitations



\- The existing AccountFullAccessRole remains outside the experimental ZSP enforcement scope.

\- Compromise of the bootstrap identity could undermine laboratory security controls.

\- Independent human approval cannot be fully demonstrated in a single-owner environment.

\- Temporary credentials remain sensitive until expiration or effective revocation.

\- Monitoring coverage depends on supported and configured AWS event sources.

\- AWS Free Plan restrictions may limit available mitigation and detection mechanisms.



\## 10. Security Validation



Each identified threat must be mapped to one or more security validation scenarios.



The effectiveness of the proposed mitigations will be evaluated during the security testing phase.



Residual risk scores will be reassessed after implementation and testing.



This document complements the initial risk assessment and represents the threat model of the proposed target architecture.

