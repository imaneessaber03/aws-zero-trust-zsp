# Zero Trust Implementation

## 1. Objective

This phase implements a Zero Trust identity and access management foundation on AWS using least privilege, temporary credentials, role separation, and independent permission boundaries.

## 2. Technologies

- AWS Identity and Access Management (IAM)
- AWS Security Token Service (STS)
- Amazon S3
- AWS CloudTrail Event History
- Terraform
- AWS CLI
- Python
- GitHub

## 3. Identity Architecture

The laboratory implements two operational IAM roles:

### Developer Role

- Read and write synthetic data within the authorized S3 prefix.
- Deny object deletion.
- Deny IAM operations.
- Deny direct role switching.
- Use temporary STS credentials.

### Auditor Role

- Read authorized S3 objects.
- Inspect permitted IAM configurations.
- Consult CloudTrail management event history.
- Deny resource modification and deletion.
- Deny direct role switching.

### JIT Administrator

The JIT administrator policy and permission boundary have been prepared. The privileged role and approval workflow will be implemented in Phase 4.

## 4. Permission Boundaries

Independent permission boundaries define the maximum identity-based permissions available to laboratory roles.

Explicit deny statements restrict sensitive operations and reduce the risk of privilege escalation caused by excessive identity policy assignments.

## 5. S3 Security Controls

- Block all public access.
- Bucket owner enforced object ownership.
- Disabled access control lists.
- Server-side encryption using SSE-S3.
- Bucket policy denying insecure transport.
- Access restricted to authorized laboratory objects.

## 6. Temporary Authentication

Developer and Auditor sessions were requested through AWS STS AssumeRole with a duration of 900 seconds.

No permanent IAM access keys were created for the laboratory roles.

## 7. Infrastructure as Code

Terraform managed 15 resources:

| Resource category | Count |
|---|---:|
| IAM permission policies | 3 |
| IAM permission boundaries | 3 |
| IAM roles | 2 |
| Policy attachments | 2 |
| S3 bucket and security configurations | 5 |
| Total | 15 |

## 8. Cost Management

The laboratory was deployed under the AWS Free Plan. Resource creation was limited to the project requirements.

All 15 Terraform-managed resources were destroyed after testing to minimize ongoing resource consumption.

## 9. Security Limitations

- The bootstrap administrator remains outside the experimental Zero Trust enforcement scope.
- MFA enforcement at the laboratory role level has not yet been validated.
- IAM policy simulation does not reproduce every real-world authorization condition.
- Temporary credentials remain valid until expiration unless effectively revoked.
- JIT approval and automated revocation are not yet implemented.
- Continuous SOC monitoring will be implemented in Phase 5.

## 10. Conclusion

The Zero Trust laboratory foundation has been implemented and tested. The infrastructure can be redeployed using Terraform for the next project phase.