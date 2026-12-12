\# Architecture Design Review



\## 1. Overview



This document concludes the security architecture and threat modeling phase of the AWS Zero Trust and Zero Standing Privilege project.



\## 2. Design Deliverables



| Deliverable | Status |

|---|---|

| Project scope and security objectives | Completed |

| Actors and identity model | Completed |

| Protected assets identification | Completed |

| Security architecture | Completed |

| Trust boundaries | Completed |

| STRIDE threat modeling | Completed |

| IAM permission matrix | Completed |

| SOC detection scenarios | Completed |



\## 3. Architecture Summary



The proposed architecture includes:



\- Four complementary security layers.

\- Eight proposed IAM roles.

\- Seven trust boundaries.

\- Thirteen identified STRIDE threats.

\- Ten proposed SOC detection rules.

\- Temporary privileged sessions with an initial target duration of 900 seconds.



\## 4. Security Design Decisions



\- Use AWS Builder ID for initial laboratory owner authentication.

\- Preserve the existing AccountFullAccessRole for bootstrap administration and recovery.

\- Implement dedicated IAM roles and permission boundaries.

\- Restrict privileged access through a trusted JIT broker.

\- Use a private S3 bucket as the primary protected laboratory resource.

\- Implement lightweight security monitoring and email notifications.

\- Use Terraform for reproducible infrastructure deployment.

\- Avoid permanent access keys and unnecessary infrastructure.



\## 5. Implementation Prerequisites



Before provisioning resources, the following requirements must be addressed:



\- Verify AWS Free Plan status.

\- Validate service availability and pricing.

\- Confirm IAM role creation and assumption capabilities.

\- Validate MFA context availability for laboratory sessions.

\- Finalize JIT request storage and approval validation.

\- Define secure temporary credential delivery.

\- Validate session revocation behavior.

\- Verify CloudTrail and EventBridge regional requirements.

\- Review Terraform plans before deployment.



\## 6. Known Limitations



\- Single-owner laboratory environment.

\- Simulated separation of duties.

\- Existing administrative bootstrap role outside ZSP enforcement.

\- Independent human approval not demonstrated.

\- Potential AWS Free Plan service restrictions.

\- Monitoring coverage dependent on service configuration.

\- Security controls not yet implemented or tested.



\## 7. Design Review Conclusion



The conceptual architecture and threat modeling deliverables are complete.



The project is ready to proceed to incremental implementation, subject to service availability, cost verification, and technical validation.



Completion of the design phase does not constitute validation of the effectiveness of the proposed security controls.



\## 8. Next Phase



Phase 3 — Zero Trust and IAM Security Controls.



The next phase will focus on implementing restricted IAM roles, least privilege policies, permission boundaries, and protected laboratory resources.

