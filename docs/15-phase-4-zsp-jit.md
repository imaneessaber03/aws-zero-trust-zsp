# Phase 4 — Zero Standing Privilege and Just-in-Time access

The JIT workflow is implemented locally, and an AWS inventory confirmed that the principal Phase 4 resources were present. The latest traceability changes are local and have not been deployed. End-to-end validation is pending.

## Workflow

1. The Developer role submits a request for `s3:DeleteObject` with a justification. The request is valid for 30 minutes and stored in DynamoDB.
2. The Approver role reviews and approves or rejects the request. A conditional write records one decision on an eligible pending request.
3. The Developer role calls the broker synchronously. The broker checks the approval and conditionally reserves the request before issuing a 15-minute STS session limited to `s3:DeleteObject` under `lab/*`.
4. EventBridge runs an expiration check every five minutes to update DynamoDB records. STS enforces credential expiry. Early revocation is a separate operation that installs a deny policy scoped to the selected session on the JIT Admin role.

The laboratory owner assumes separate Developer and Approver roles from the existing `AccountFullAccessRole`. IAM enforces the role boundaries. The two roles can be used by the same person, and credential retrieval is scoped to the Developer role rather than bound to the specific AWS session that submitted the request.

## AWS inventory

| Terraform configuration | Observed in AWS | Verification pending |
| --- | --- | --- |
| Eight ZTLab roles and eight managed policies | All eight roles and eight policies were present. Each identity policy showed one attachment and each boundary showed one use. | Exact attachments, trust policies, inline execution policies and effective permissions |
| Request, Approval, Broker and Revocation Lambdas | Four functions in `eu-north-1`, using Python 3.13, 128 MiB and a 30-second timeout | Deployed code, execution roles, async settings and CloudWatch log groups |
| DynamoDB JIT requests table | Active, on-demand billing, `request_id` partition key, and TTL enabled on `ttl`. Deletion protection was disabled as configured. | Workflow transitions and record cleanup |
| EventBridge expiration rule | Enabled at five-minute intervals with the revocation function as its target and `EXPIRE` as its input | Lambda invocation permission and successful scheduled runs |
| Lab S3 bucket | Bucket in `eu-north-1` with all four public access blocks, AES256 default encryption and `BucketOwnerEnforced` ownership | Bucket policy enforcing TLS |

The inventory checked resource configurations. It did not inspect Terraform state, read objects or request records, or invoke any function. No AWS resources were changed.

## Local traceability changes

Approval and rejection require the expected Developer role label both in the application check and in the conditional DynamoDB write. The request, decision and successful issuance record their Lambda execution identifiers alongside the workflow request identifier. The STS session name also contains the workflow request identifier. These fields support correlation with Lambda and STS activity. They do not establish the caller's individual AWS session.

Existing requests can still progress when the new fields are absent. The broker returns credentials in its synchronous response and stores session metadata in DynamoDB.

## Validation still required

- Run `py -B -m unittest discover -s tests -p test_jit_traceability.py -v` from the repository root with Python installed. The test process could not start in the review environment because no Python interpreter was detected.
- Verify effective IAM permissions and the deployed version before authorizing an end-to-end JIT test.
- Validate early revocation and define cleanup for per-session IAM deny policies before repeated use. Review recovery for requests left in `ISSUING` and confirm synchronous credential delivery.
- Check AWS Free Plan coverage and observed usage. The schedule creates 288 planned runs per day before retries, and each expiration check scans the request table.
