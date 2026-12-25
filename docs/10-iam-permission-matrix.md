\# IAM Roles and Permission Matrix



\## 1. Overview



This document defines the proposed IAM roles, access permissions, trust relationships, and authorization restrictions for the Zero Trust and Zero Standing Privilege laboratory.



All permissions follow the principle of least privilege.



\## 2. Laboratory IAM Roles



| Role Name | Role Type | Purpose |

|---|---|---|

| ZTLab-DeveloperRole | User | Restricted development access |

| ZTLab-AuditorRole | User | Read-only security auditing |

| ZTLab-ApproverRole | User | JIT request approval |

| ZTLab-JITAdminRole | User | Temporary privileged access |

| ZTLab-SOCAnalystRole | User | Security monitoring and investigation |

| ZTLab-JITBrokerRole | Service | JIT validation and credential issuance |

| ZTLab-RevocationRole | Service | Controlled session revocation |

| ZTLab-MonitoringRole | Service | Security detection and notifications |



\## 3. User Permission Matrix



| Permission | Developer | Auditor | Approver | JIT Admin | SOC Analyst |

|---|---|---|---|---|---|

| Read authorized S3 objects | Allow | Allow | Deny | Temporary | Deny |

| Write authorized S3 objects | Allow | Deny | Deny | Temporary | Deny |

| Delete authorized S3 objects | Deny | Deny | Deny | Temporary | Deny |

| Read IAM configurations | Deny | Allow | Deny | Temporary | Allow |

| Modify IAM configurations | Deny | Deny | Deny | Deny | Deny |

| Submit JIT requests | Allow | Deny | Deny | Deny | Deny |

| Approve JIT requests | Deny | Deny | Allow | Deny | Deny |

| Read CloudTrail events | Deny | Allow | Deny | Deny | Allow |

| Modify monitoring configurations | Deny | Deny | Deny | Deny | Deny |

| Modify Lambda functions | Deny | Deny | Deny | Deny | Deny |

| Delete the S3 bucket | Deny | Deny | Deny | Deny | Deny |



Deny indicates an operation that must not be authorized. The implementation may use implicit or explicit denial depending on the security requirement.



\## 4. Proposed AWS API Permissions



\### Developer Role



\- s3:ListBucket

\- s3:GetObject

\- s3:PutObject

\- lambda:InvokeFunction — JIT request and broker functions. Use synchronous invocation for credential delivery.



S3 permissions must be restricted to authorized laboratory resources and object prefixes.



\### Auditor Role



\- iam:ListRoles

\- iam:GetRole

\- iam:ListAttachedRolePolicies

\- iam:ListRolePolicies

\- iam:GetRolePolicy

\- iam:GetPolicy

\- iam:GetPolicyVersion

\- cloudtrail:LookupEvents

\- s3:ListBucket

\- s3:GetObject



\### Approver Role



\- lambda:InvokeFunction — dedicated JIT approval function only.



The approver must not issue privileged credentials or directly assume the privileged role.



\### JIT Administrator Role



\- s3:ListBucket

\- s3:GetObject

\- s3:PutObject

\- s3:DeleteObject

\- iam:ListRoles

\- iam:GetRole

\- iam:ListAttachedRolePolicies



Permissions must remain limited to approved laboratory operations.



The AdministratorAccess managed policy must not be attached to this role.



\### SOC Analyst Role



\- cloudtrail:LookupEvents

\- iam:ListRoles

\- iam:GetRole

\- iam:ListAttachedRolePolicies



Additional read-only permissions may be evaluated during monitoring implementation.



\## 5. Service Role Permissions



\### JIT Broker Role



\- sts:AssumeRole — restricted to ZTLab-JITAdminRole.

\- Minimal permissions required for request and approval validation.

\- Restricted execution logging permissions.



\### Revocation Role



\- iam:PutRolePolicy — restricted to the designated JIT role.

\- Minimal permissions required for revocation automation.

\- Restricted execution logging permissions.



The revocation mechanism must be reviewed carefully because iam:PutRolePolicy is a sensitive permission.



\### Monitoring Role



\- sns:Publish — restricted to the security notification topic.

\- Minimal permissions required for event processing.

\- Restricted execution logging permissions.



\## 6. Permission Boundary Strategy



Permission boundaries will define the maximum identity-based permissions available to laboratory roles.



Security requirements include:



\- Prevent unauthorized privilege escalation.

\- Prevent unauthorized boundary removal or replacement.

\- Restrict sensitive IAM operations.

\- Restrict access to protected resources.

\- Apply explicit deny statements where required.



Permission boundaries do not grant permissions by themselves.



Resource-based policies and role trust relationships must also be evaluated.



\## 7. Trust Relationship Strategy



The privileged JIT role must trust only the authorized JIT broker role for the normal laboratory workflow.



Laboratory users must not directly assume the privileged role.



Lambda execution roles must use restricted service trust relationships.



The existing AccountFullAccessRole remains outside the experimental ZSP enforcement scope.



\## 8. Temporary Access Requirements



\- Initial privileged session duration: 900 seconds.

\- Mandatory access justification.

\- Approval validation before credential issuance.

\- Restricted session permissions.

\- No permanent access keys.

\- No credential exposure in logs.

\- Session expiration and controlled early revocation.



\## 9. Implementation Constraints



The permission matrix represents the proposed authorization design rather than deployed IAM policies.



Some AWS list and audit operations require wildcard resource scope.



The final IAM policies must use resource-level restrictions wherever supported.



The request storage mechanism, approval validation, credential delivery, and revocation strategy must be finalized before deployment.



Independent human approval cannot be fully demonstrated in the single-owner laboratory.



All proposed services and permissions must be validated against AWS Free Plan constraints.



\## 10. Security Validation



The implementation must demonstrate:



\- Authorized development access.

\- Read-only auditor access.

\- Unauthorized IAM modification denial.

\- Direct privileged role assumption denial.

\- Successful approved JIT access.

\- Access denial after session expiration.

\- Protection against unauthorized permission boundary removal.

\- Restricted access to monitoring configurations.



Test results will be documented during the security validation phase.

