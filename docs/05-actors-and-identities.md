\# Actors and Identity Model



\## 1. Overview



The architecture defines distinct security actors to enforce least privilege, separation of duties, and controlled privileged access.



\## 2. Security Actors



\### Developer



\- Access authorized development resources.

\- Perform limited development operations.

\- Request temporary privilege elevation.

\- No permanent administrative permissions.



\### Administrator



\- Perform authorized administrative operations.

\- Obtain elevated permissions through JIT access.

\- Use temporary AWS STS credentials.

\- No standing administrative permissions within the laboratory role.



\### Auditor



\- Review IAM configurations and permissions.

\- Access authorized security logs.

\- Verify compliance with security policies.

\- Read-only access.



\### Approver



\- Review privileged access requests.

\- Evaluate access justification.

\- Approve or reject JIT requests.

\- No direct administrative permissions.

\- Self-approval must be prevented in the target design.



\### SOC Analyst



\- Monitor security events.

\- Analyze suspicious IAM activities.

\- Investigate security alerts.

\- Access authorized audit logs.

\- No infrastructure modification permissions.



\## 3. Laboratory Owner



The existing AccountFullAccessRole is retained for laboratory administration, infrastructure deployment, and recovery.



This role remains outside the experimental Zero Standing Privilege enforcement scope.



\## 4. Security Principles



\- Least privilege.

\- Separation of duties.

\- Strong authentication.

\- Temporary privileged access.

\- Explicit authorization.

\- Accountability and traceability.

\- No long-term access keys.



\## 5. Identity Implementation Strategy



The laboratory will use distinct IAM roles and temporary AWS STS sessions to represent security actors.



AWS Builder ID provides the initial authentication mechanism for the laboratory owner.



Role trust relationships and permission boundaries will be defined during the architecture and implementation phases.



\## 6. Laboratory Limitations



\- Single AWS project.

\- Single project owner.

\- Simulated security actors.

\- No independent human approval demonstrated by role simulation alone.

\- Existing administrative access retained for laboratory management.

\- AWS Free Plan service availability constraints.



The implementation demonstrates Zero Trust and Zero Standing Privilege principles within a controlled laboratory scope rather than account-wide enforcement.

