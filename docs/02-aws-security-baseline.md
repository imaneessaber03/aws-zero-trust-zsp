\# AWS Security Baseline Assessment



\## 1. Assessment Information



\- Assessment date: December 10, 2026

\- Environment: AWS Free Plan

\- Region: eu-north-1

\- Assessment type: Initial IAM security review

\- Method: AWS CLI identity verification and AWS Management Console inspection



\## 2. Assessment Objective



Evaluate the existing identity and access management configuration before implementing Zero Trust and Zero Standing Privilege security controls.



\## 3. Existing IAM Role



| Parameter | Observed Configuration |

|---|---|

| Role Name | AccountFullAccessRole |

| Attached Policy | AdministratorAccess |

| Policy Type | AWS Managed Policy |

| Maximum Session Duration | 12 hours |

| Sign-in Duration | 90 days |

| Permissions Boundary | Not configured |

| Authorized Services Displayed | 474 |

| Authentication | Temporary STS session |



The sign-in duration must not be interpreted as the lifetime of an individual STS token.



\## 4. Permission Policy Analysis



The AdministratorAccess policy provides broad administrative permissions.



Its authorization model is represented as follows:



```json

{

&#x20;   "Version": "2012-10-17",

&#x20;   "Statement": \[

&#x20;       {

&#x20;           "Effect": "Allow",

&#x20;           "Action": "\*",

&#x20;           "Resource": "\*"

&#x20;       }

&#x20;   ]

}

```



Effective access remains subject to other applicable AWS authorization controls and account restrictions.



\### Security Findings



\- Broad administrative privileges.

\- No permissions boundary configured on the inspected role.

\- Potentially excessive permissions for routine operations.

\- Increased potential impact of privileged session compromise.



\## 5. Trust Policy Analysis



The following trust policy was observed:



```json

{

&#x20;   "Version": "2012-10-17",

&#x20;   "Statement": \[

&#x20;       {

&#x20;           "Effect": "Allow",

&#x20;           "Principal": {

&#x20;               "Service": "account-access.amazonaws.com"

&#x20;           },

&#x20;           "Action": \[

&#x20;               "sts:AssumeRole",

&#x20;               "sts:SetContext"

&#x20;           ]

&#x20;       }

&#x20;   ]

}

```



\### Observations



\- A specific AWS service principal is trusted.

\- STS role assumption is authorized.

\- Session identity context can be associated with the role.

\- No explicit conditions are present in the inspected trust policy.



The absence of explicit conditions does not establish that authentication controls are absent elsewhere in the AWS sign-in process.



\## 6. Session Revocation



AWS provides a native role session revocation mechanism using the AWSRevokeOlderSessions inline policy.



The console displayed an example based on the following condition:



```json

"Condition": {

&#x20;   "DateLessThan": {

&#x20;       "aws:TokenIssueTime": "\[policy creation time]"

&#x20;   }

}

```



The mechanism denies requests from sessions issued before a specified reference time.



Important considerations:



\- Multiple existing sessions may be affected.

\- New sessions may still be created.

\- Session revocation is different from natural STS token expiration.

\- The revocation mechanism was inspected but not activated.



\## 7. Role Tags



The inspected role contains the OwnerLocalUserId tag.



Its value is intentionally excluded from this documentation to protect identity-related information.



The existing tag was not modified.



\## 8. Last Accessed Information



The IAM console displayed 474 authorized services associated with the role.



Examples of services with recorded access activity include:



\- AWS IAM

\- IAM Access Analyzer

\- AWS STS

\- AWS User Notifications

\- IAM Identity Center

\- AWS Sign-in

\- AWS Cost Explorer



This information indicates a broad authorization surface.



It does not establish that all listed services were deployed, successfully used, activated or billed.



\## 9. Security Control Assessment



| Security Control | Initial Status |

|---|---|

| Builder ID MFA | Configured |

| Temporary Credentials | Validated |

| Permanent Local Access Keys | Not manually created |

| Specific Trust Principal | Present |

| Least Privilege | Not implemented for inspected role |

| Permissions Boundary | Absent |

| JIT Privilege Elevation | Not demonstrated |

| Automated Approval | Not demonstrated |

| Automated Session Revocation | Not implemented |

| Custom Security Monitoring | Not implemented |



\## 10. Conclusion



The initial environment supports temporary authentication but retains broad administrative access through AccountFullAccessRole.



Temporary credentials alone do not eliminate standing administrative entitlements.



The target architecture will introduce dedicated laboratory roles, granular permissions, controlled privilege elevation, short-lived sessions and security monitoring.



The existing administrative role will remain unchanged to preserve account management access.



The laboratory will demonstrate ZSP principles without claiming that standing privileges have been eliminated across the entire AWS account.

