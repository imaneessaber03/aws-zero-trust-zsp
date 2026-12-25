# Phase 4 — Zero Standing Privilege and Just-in-Time access

This repository contains the JIT workflow, and an AWS inventory confirmed that the main Phase 4 resources were present. The latest traceability changes have not been deployed. End-to-end validation is pending.

## Why use just-in-time access?

The Developer role can read and write lab objects during routine work. Its permission boundary explicitly denies object deletion. Phase 4 gives the laboratory a separate, time-limited path for an operation that needs approval. IAM controls which role can call each Lambda, DynamoDB records the decision, and AWS STS issues temporary credentials after the broker verifies the approval.

## Example workflow

Consider a developer who needs to remove a disposable test object under `lab/`. The following steps describe the expected workflow. They do not report an executed deletion.

| Step | What happens | Security control |
| --- | --- | --- |
| Submit | The Developer invokes [JITRequest](../lambda/jit_request.py) with `s3:DeleteObject` and a justification. DynamoDB stores a new `PENDING` record with a unique `request_id` and a 30-minute validity window. | The handler accepts only the configured operation and a 900-second session duration. The caller cannot set the stored requester label. |
| Decide | The Approver uses [JITApproval](../lambda/jit_approval.py) to review the justification and record `APPROVED` or `REJECTED`. | A conditional DynamoDB write allows one decision while the request is pending and within its validity window. The latest local version also requires the expected Developer label in that write. |
| Issue | The Developer calls [JITBroker](../lambda/jit_broker.py) synchronously with the request ID. The broker verifies the approval, reserves the request as `ISSUING`, and calls STS. After recording the session expiry, the broker marks the request `CONSUMED` and returns the credentials to the caller. | The conditional reservation prevents parallel calls from using the same approval. The STS session policy permits only `s3:DeleteObject` under `lab/*` for 15 minutes. The policy covers the whole prefix, so an approved request does not restrict the session to the example object. |
| Expire | STS expires the credentials at the session deadline. The [EventBridge rule](../infra/jit-eventbridge.tf) calls [JITRevocation](../lambda/jit_revocation.py) every five minutes with `EXPIRE` to update eligible records. | STS enforces credential expiry. The scheduled job updates DynamoDB status, so the recorded status can lag behind the actual expiry. DynamoDB TTL separately handles record cleanup using a timestamp set seven days after creation. |

Early revocation uses a separate `REVOKE` action that adds an IAM deny policy targeting the selected session on the JIT Admin role. Its effectiveness and the cleanup of those policies still need validation. The scheduled EventBridge rule sends only `EXPIRE`.

## Identity and audit trail

The owner assumes the Developer and Approver roles from the existing `AccountFullAccessRole`. The Developer can call JITRequest and JITBroker. The Approver can call JITApproval. The JIT Admin role trusts the broker's execution role. This demonstrates separation of duties between roles in a single-owner lab. Independent human approval would require two distinct operators, and the current broker authorizes retrieval by role without binding it to the submitting AWS session. See the [IAM permission matrix](10-iam-permission-matrix.md).

For a successful request, use the DynamoDB `request_id` to follow the deposit, decision, and issuance. The latest local version adds three Lambda execution IDs:

| Field | Audit use |
| --- | --- |
| `request_lambda_request_id` | Locate the Lambda execution that created the request. |
| `decision_lambda_request_id` | Locate the execution that recorded the approval or rejection. |
| `issuance_lambda_request_id` | Locate the broker execution that recorded a successful issuance. |

The broker names the STS session `JIT-<request_id>` to help correlate the role assumption with the request record. Lambda execution IDs identify executions and do not establish the principal that invoked them. Existing requests can still progress without the new fields. The broker stores session metadata in DynamoDB and returns the credentials in its synchronous response, which must be handled as sensitive data.

## AWS inventory

| Terraform configuration | Observed in AWS | Verification pending |
| --- | --- | --- |
| Eight ZTLab roles and eight managed policies | All eight roles and eight policies were present. Each identity policy showed one attachment and each boundary showed one use. | Exact attachments, trust policies, inline execution policies and effective permissions |
| Request, Approval, Broker and Revocation Lambdas | Four functions in `eu-north-1`, using Python 3.13, 128 MiB and a 30-second timeout | Deployed code, execution roles, async settings and CloudWatch log groups |
| DynamoDB JIT requests table | Active, on-demand billing, `request_id` partition key, and TTL enabled on `ttl`. Deletion protection was disabled as configured. | Workflow transitions and record cleanup |
| EventBridge expiration rule | Enabled at five-minute intervals with the revocation function as its target and `EXPIRE` as its input | Lambda invocation permission and successful scheduled runs |
| Lab S3 bucket | Bucket in `eu-north-1` with all four public access blocks, AES256 default encryption and `BucketOwnerEnforced` ownership | Bucket policy enforcing TLS |

The inventory checked resource configurations. It did not inspect Terraform state, read objects or request records, or invoke any function. No AWS resources were changed.

## Validation still required

- Run `py -B -m unittest discover -s tests -p test_jit_traceability.py -v` from the repository root with Python installed. These simulated tests check creation, decision and issuance correlation, requester validation, and compatibility with existing records. The test process could not start in the review environment because no Python interpreter was detected.
- Verify effective IAM permissions and the deployed version before authorizing an end-to-end JIT test. Expected results include denial of cross-role invocations, refusal to issue credentials for a pending or rejected request, and one successful issuance for a valid approval. Verify that the session permits deletion under `lab/*` and denies it outside the prefix.
- Validate early revocation and define cleanup for per-session IAM deny policies before repeated use. Review recovery for requests left in `ISSUING` and confirm synchronous credential delivery.
- Check AWS Free Plan coverage and observed usage. The schedule creates 288 planned runs per day before retries, and each expiration check scans the request table.
