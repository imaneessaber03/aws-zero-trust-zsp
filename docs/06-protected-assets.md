\# Protected Assets and Security Requirements



\## 1. Overview



This document identifies the AWS resources and security-sensitive assets that must be protected within the Zero Trust and Zero Standing Privilege laboratory.



\## 2. Identity and Access Management Assets



\### IAM Roles



\- Criticality: Critical.

\- Protect role trust relationships.

\- Prevent unauthorized role assumption.

\- Restrict administrative permissions.



\### IAM Policies



\- Criticality: Critical.

\- Enforce least privilege.

\- Prevent unauthorized policy modification.

\- Restrict privilege escalation.



\### Permission Boundaries



\- Criticality: Critical.

\- Define maximum allowed identity-based permissions.

\- Prevent unauthorized modification or removal.



\### AWS STS Credentials



\- Criticality: Critical.

\- Use temporary credentials.

\- Limit privileged session duration.

\- Prevent credential exposure.

\- Support session expiration and revocation.



\## 3. Protected Data Resources



\### Amazon S3



\- Criticality: High.

\- Serve as the target resource for access control testing.

\- Store non-sensitive laboratory data.

\- Block public access.

\- Restrict read, write, and administrative operations.

\- Enforce encryption at rest.



\## 4. Automation Resources



\### AWS Lambda



\- Criticality: High.

\- Support JIT access automation.

\- Implement access revocation mechanisms.

\- Use restricted execution roles.

\- Prevent unauthorized function modification.



\### Amazon EventBridge



\- Criticality: High.

\- Trigger security automation workflows.

\- Support scheduled access revocation.

\- Restrict unauthorized rule modification.



\## 5. Security Monitoring Resources



\### AWS CloudTrail



\- Criticality: Critical.

\- Record supported AWS API activities.

\- Provide auditability and traceability.

\- Detect sensitive IAM operations.

\- Protect audit records against unauthorized modification.



\### Amazon SNS



\- Criticality: High.

\- Deliver security notifications.

\- Restrict unauthorized publishing.

\- Protect notification configuration.



\## 6. Local and Repository Assets



\- Terraform configuration files.

\- Terraform state files.

\- IAM policy definitions.

\- Lambda source code.

\- Security documentation.

\- Test results and evidence.

\- Local authentication configuration.



Sensitive files, temporary credentials, and Terraform state files must not be published to GitHub.



\## 7. Security Requirements



\- Strong authentication.

\- Least privilege.

\- Temporary privileged access.

\- Separation of duties.

\- Explicit authorization.

\- Data confidentiality and integrity.

\- Security monitoring.

\- Auditability and traceability.



\## 8. Deployment Constraints



All AWS resources must be evaluated against AWS Free Plan service availability and pricing before deployment.



Only minimal laboratory resources will be provisioned.



No production data or sensitive personal information will be used.



Infrastructure deployment must be reviewed using Terraform plan before execution.

