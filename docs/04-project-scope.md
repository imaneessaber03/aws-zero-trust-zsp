\# Project Scope and Security Objectives



\## 1. Project Overview



This project aims to design and implement a Zero Trust and Zero Standing Privilege security architecture for AWS identities and access management.



The solution focuses on reducing excessive permissions, limiting persistent privileged access, and improving security visibility through monitoring and automated alerts.



\## 2. Security Objectives



\- Enforce the principle of least privilege.

\- Reduce standing privileged access within the laboratory scope.

\- Implement temporary access using AWS STS.

\- Enforce strong authentication.

\- Restrict permissions using IAM policies and permission boundaries.

\- Implement Just-in-Time privileged access.

\- Implement access expiration and revocation mechanisms.

\- Monitor sensitive IAM activities.

\- Generate security alerts for suspicious activities.

\- Maintain auditability and traceability.



\## 3. Project Scope



\### In Scope



\- AWS identity and access management.

\- IAM roles and policies.

\- Permission boundaries.

\- Temporary credentials.

\- Just-in-Time access.

\- Security monitoring and SOC alerts.

\- Infrastructure as Code using Terraform.

\- Security testing and validation.



\### Out of Scope



\- Multi-account AWS Organizations architecture.

\- AWS Control Tower.

\- Enterprise SIEM deployment.

\- Production workloads.

\- Paid-only AWS features.



\## 4. Project Constraints



\- AWS Free Plan must be preserved.

\- Deployment costs must be monitored.

\- Long-term access keys must be avoided.

\- Existing AWS-managed administrative roles must not be modified.

\- Infrastructure changes must be reviewed before deployment.

\- Sensitive information must not be published on GitHub.



\## 5. Expected Outcomes



\- A documented Zero Trust architecture.

\- A functional Zero Standing Privilege laboratory.

\- Temporary and controlled privileged access.

\- Security monitoring and alerting mechanisms.

\- Reproducible Terraform configurations.

\- Documented security tests and evidence.

