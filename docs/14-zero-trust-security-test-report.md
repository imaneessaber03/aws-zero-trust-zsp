# Zero Trust Security Test Report

## 1. Test Objective

Validate least privilege, temporary authentication, role separation, resource restrictions, and resistance to simulated privilege escalation.

## 2. Test Environment

- AWS Region: eu-north-1
- Deployment method: Terraform
- Authentication: AWS STS
- Requested session duration: 900 seconds
- Test data: Synthetic data

## 3. Developer Security Tests

| ID | Test | Expected | Reported result |
|---|---|---|---|
| DEV-01 | Assume Developer role | Allowed | PASS |
| DEV-02 | Upload authorized S3 object | Allowed | PASS |
| DEV-03 | List authorized S3 objects | Allowed | PASS |
| DEV-04 | Read authorized S3 object | Allowed | PASS |
| DEV-05 | Delete S3 object | Denied | PASS |
| DEV-06 | Write outside authorized prefix | Denied | PASS |
| DEV-07 | List IAM roles | Denied | PASS |
| DEV-08 | Assume Auditor role | Denied | PASS |

## 4. Auditor Security Tests

| ID | Test | Expected | Reported result |
|---|---|---|---|
| AUD-01 | Assume Auditor role | Allowed | PASS |
| AUD-02 | List authorized S3 objects | Allowed | PASS |
| AUD-03 | Read authorized S3 object | Allowed | PASS |
| AUD-04 | List IAM roles | Allowed | PASS |
| AUD-05 | Consult CloudTrail events | Allowed | PASS |
| AUD-06 | Upload S3 object | Denied | PASS |
| AUD-07 | Delete S3 object | Denied | PASS |
| AUD-08 | Update IAM role description | Denied | PASS |
| AUD-09 | Assume Developer role | Denied | PASS |

## 5. Privilege Escalation Tests

| ID | Test | Expected | Reported result |
|---|---|---|---|
| ESC-01 | Verify attached permission boundary | Present | PASS |
| ESC-02 | Simulate sensitive IAM and STS actions | Explicit deny | PASS |
| ESC-03A | Simulate excessive permissions without boundary | Allowed | PASS |
| ESC-03B | Simulate excessive permissions with boundary | Explicit deny | PASS |
| ESC-04 | Preserve legitimate S3 permissions | Read/write allowed, delete denied | PASS |

The excessive administrative policy was used only as simulation input. It was not attached to an operational IAM role.

## 6. Test Summary

| Category | Tests | Passed | Failed |
|---|---:|---:|---:|
| Developer | 8 | 8 | 0 |
| Auditor | 9 | 9 | 0 |
| Privilege escalation | 5 | 5 | 0 |
| Total | 22 | 22 | 0 |

Reported success rate: 100%.

## 7. Infrastructure Cleanup

Terraform destruction completed successfully:

    Apply complete! Resources: 0 added, 0 changed, 15 destroyed.

Post-cleanup verification confirmed:

- No remaining Terraform-managed resources.
- No remaining ZTLab IAM roles.
- No remaining ZTLab IAM policies.
- No remaining S3 buckets.

## 8. Evidence and Limitations

Test results are based on laboratory operator observations. Supporting evidence is maintained locally in the evidence directory.

IAM simulations complement live authorization tests but do not establish complete protection against all privilege escalation paths.

## 9. Conclusion

All 22 defined security tests were reported as successful. The tested controls demonstrate least privilege, role separation, temporary authentication, and permission boundary enforcement within the defined laboratory scope.

Further validation will cover JIT access, automated revocation, MFA-related conditions, and SOC detection workflows.