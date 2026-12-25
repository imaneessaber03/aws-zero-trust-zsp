\# Zero Trust and Zero Standing Privilege Architecture



\## 1. Architecture Overview



The proposed architecture implements identity-centric security controls within a single AWS laboratory environment.



The architecture consists of four complementary security layers:



\- Strong authentication.

\- Zero Trust access control.

\- Zero Standing Privilege and Just-in-Time access.

\- Security monitoring and SOC alerting.



\## 2. Conceptual Architecture



```mermaid

flowchart TD

&#x20;   LOCAL\["VS Code / AWS CLI / Terraform"]

&#x20;   GIT\["Private GitHub Repository"]

&#x20;   AUTH\["AWS Builder ID + MFA"]

&#x20;   OWNER\["AccountFullAccessRole - Bootstrap"]



&#x20;   LOCAL --> AUTH

&#x20;   LOCAL --> GIT

&#x20;   AUTH --> OWNER



&#x20;   subgraph ZT\["Zero Trust Laboratory"]

&#x20;       DEV\["Developer Role"]

&#x20;       AUD\["Auditor Role"]

&#x20;       SOC\["SOC Analyst Role"]

&#x20;       APP\["Approver Role"]

&#x20;       IAM\["IAM Policies and Permission Boundaries"]



&#x20;       IAM -.-> DEV

&#x20;       IAM -.-> AUD

&#x20;       IAM -.-> SOC

&#x20;       IAM -.-> APP

&#x20;   end



&#x20;   OWNER -.-> DEV

&#x20;   OWNER -.-> AUD

&#x20;   OWNER -.-> SOC

&#x20;   OWNER -.-> APP



&#x20;   subgraph ZSP\["Zero Standing Privilege"]

&#x20;       REQ\["JIT Access Request"]

&#x20;       APPROVAL\["Approval Decision"]

&#x20;       BROKER\["Lambda JIT Broker"]

&#x20;       STS\["AWS STS AssumeRole"]

&#x20;       ADMIN\["Temporary JIT Administrator Session"]

&#x20;       EXP\["Expiration and Revocation"]

&#x20;       SCHED\["EventBridge Scheduler"]



&#x20;       REQ --> APPROVAL

&#x20;       APPROVAL --> BROKER

&#x20;       BROKER --> STS

&#x20;       STS --> ADMIN

&#x20;       ADMIN --> EXP

&#x20;       SCHED --> EXP

&#x20;   end



&#x20;   DEV --> REQ

&#x20;   APP --> APPROVAL



&#x20;   S3\["Private S3 Laboratory Bucket"]



&#x20;   DEV -->|Restricted access| S3

&#x20;   AUD -->|Read-only access| S3

&#x20;   ADMIN -->|Approved privileged access| S3



&#x20;   subgraph MON\["Security Monitoring and SOC"]

&#x20;       CT\["AWS CloudTrail"]

&#x20;       EB\["Amazon EventBridge"]

&#x20;       DET\["Lambda Security Detection"]

&#x20;       SNS\["Amazon SNS"]

&#x20;       EMAIL\["Email Alerts"]



&#x20;       CT --> EB

&#x20;       EB --> DET

&#x20;       DET --> SNS

&#x20;       SNS --> EMAIL

&#x20;   end



&#x20;   STS -.-> CT

&#x20;   IAM -.-> CT

&#x20;   S3 -.-> CT

&#x20;   BROKER -.-> CT

&#x20;   SOC -->|Authorized audit access| CT

```



The diagram represents the proposed logical architecture. It does not indicate that the resources have already been deployed.



\## 3. Authentication Layer



AWS Builder ID and MFA provide the initial authentication mechanism for the laboratory owner.



The existing AccountFullAccessRole is retained for infrastructure deployment, laboratory administration, and recovery.



This bootstrap role remains outside the experimental ZSP enforcement scope.



\## 4. Zero Trust Layer



The Zero Trust layer implements:



\- Dedicated IAM roles.

\- Least privilege policies.

\- Restricted trust relationships.

\- Permission boundaries.

\- Explicit denial of unauthorized operations.

\- Resource-level access restrictions where supported.



Each request must be evaluated against applicable authorization policies.



\## 5. Zero Standing Privilege Layer



The proposed JIT workflow includes:



1\. Privileged access request.

2\. Request justification.

3\. Approval or rejection.

4\. Validation by a trusted JIT broker.

5\. Temporary credential issuance using AWS STS.

6\. Execution of authorized operations.

7\. Session expiration or early revocation.

8\. Audit and traceability.



The initial target session duration is 15 minutes.



Direct assumption of the privileged role by the requester must be prevented.



The broker must validate the request identity, approval status, permitted operations, resource scope, and session duration.



Temporary credentials must not be exposed in logs or stored in the GitHub repository.

In the single-owner lab, the owner assumes the Developer role to submit and retrieve a request and the Approver role to decide it. IAM controls access to each function. The workflow records fixed role labels, so they establish the expected role for each step. The direct Lambda invocation does not bind retrieval to the specific AWS session that submitted the request.

DynamoDB links creation, decision, and successful issuance through the business `request_id` and records the Lambda execution IDs in `request_lambda_request_id`, `decision_lambda_request_id`, and `issuance_lambda_request_id`. The execution IDs correlate Lambda logs. The STS session name `JIT-<request_id>` correlates the issuance with the request. Use synchronous broker invocation to receive temporary credentials. Existing records may lack the new fields, and the workflow can still process them.



The detailed request storage and approval mechanism will be finalized before implementation.



\## 6. Protected Resource Layer



A private Amazon S3 bucket will serve as the primary laboratory resource.



Security requirements include:



\- S3 Block Public Access.

\- Encryption at rest.

\- Restricted object access.

\- Separation of read, write, and administrative permissions.

\- Non-sensitive test data.



\## 7. Security Monitoring Layer



AWS CloudTrail will provide visibility into supported AWS API activities.



Amazon EventBridge will support event-driven detection and automation.



AWS Lambda will process selected security events.



Amazon SNS will deliver security notifications by email.



S3 object-level activity monitoring requires separate evaluation because CloudTrail data events are not included in standard event history.



\## 8. Infrastructure as Code



Terraform will be used to provision supported laboratory resources.



All infrastructure changes must be reviewed using Terraform plan before deployment.



Terraform state files and sensitive configuration must remain protected.



\## 9. Architecture Constraints



\- Single AWS project.

\- Single laboratory owner.

\- Simulated security actors.

\- Existing administrative bootstrap access retained.

\- AWS Free Plan service availability restrictions.

\- No permanent access keys.

\- No production data.

\- No account-wide ZSP enforcement claim.



The availability and pricing of all proposed AWS services must be validated before deployment.



\## 10. Expected Security Outcomes



\- Reduced excessive permissions within the laboratory.

\- Controlled temporary privileged access.

\- Prevention of unauthorized privilege escalation.

\- Restricted access to protected resources.

\- Improved security visibility.

\- Automated security notifications.

\- Reproducible infrastructure and documented security tests.

