
import os
import time
import uuid
import json

import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
sts = boto3.client("sts")

TABLE_NAME = os.environ["TABLE_NAME"]
JIT_ROLE_ARN = os.environ["JIT_ROLE_ARN"]
BUCKET_NAME = os.environ["BUCKET_NAME"]

table = dynamodb.Table(TABLE_NAME)

REQUESTER = "ZTLab-DeveloperRole"
APPROVER = "ZTLab-ApproverRole"

ALLOWED_PERMISSION = "s3:DeleteObject"
SESSION_DURATION = 900


def lambda_handler(event, context):

    if not isinstance(event, dict):
        return {
            "success": False,
            "error": "Invalid request format"
        }

    request_id = event.get("request_id", "")

    if not isinstance(request_id, str):
        return {
            "success": False,
            "error": "Invalid request ID"
        }

    try:
        request_id = str(uuid.UUID(request_id))
    except ValueError:
        return {
            "success": False,
            "error": "Invalid request ID"
        }

    # Retrieve the request
    response = table.get_item(
        Key={"request_id": request_id},
        ConsistentRead=True
    )

    item = response.get("Item")

    if not item:
        return {
            "success": False,
            "error": "Request not found"
        }

    now = int(time.time())

    # Validate requester identity
    if item.get("requester") != REQUESTER:
        return {
            "success": False,
            "error": "Unauthorized requester"
        }

    # Validate approval status
    if item.get("status") != "APPROVED":
        return {
            "success": False,
            "error": "Request is not approved or already consumed"
        }

    # Validate approver identity
    if item.get("decided_by") != APPROVER:
        return {
            "success": False,
            "error": "Unauthorized approval"
        }

    # Prevent self-approval
    if item.get("requester") == item.get("decided_by"):
        return {
            "success": False,
            "error": "Self-approval is forbidden"
        }

    # Validate request expiration
    if int(item["expires_at"]) <= now:
        return {
            "success": False,
            "error": "Request has expired"
        }

    # Validate permission scope
    if item.get("requested_permission") != ALLOWED_PERMISSION:
        return {
            "success": False,
            "error": "Unauthorized permission"
        }

    # Validate session duration
    if item.get("duration_seconds") != SESSION_DURATION:
        return {
            "success": False,
            "error": "Invalid session duration"
        }

    session_name = f"JIT-{request_id}"

    # Atomically reserve the request before issuing credentials
    try:
        table.update_item(
            Key={"request_id": request_id},
            UpdateExpression=(
                "SET #status = :issuing, "
                "consumed_at = :now, "
                "session_name = :session_name"
            ),
            ConditionExpression=(
                "#status = :approved AND "
                "expires_at > :now AND "
                "requester = :requester AND "
                "decided_by = :approver AND "
                "requested_permission = :permission AND "
                "duration_seconds = :duration"
            ),
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":issuing": "ISSUING",
                ":approved": "APPROVED",
                ":now": now,
                ":session_name": session_name,
                ":requester": REQUESTER,
                ":approver": APPROVER,
                ":permission": ALLOWED_PERMISSION,
                ":duration": SESSION_DURATION
            }
        )

    except ClientError as error:
        if (
            error.response["Error"]["Code"]
            == "ConditionalCheckFailedException"
        ):
            return {
                "success": False,
                "error": "Request is no longer eligible"
            }

        raise

    # Restrict the temporary session to the approved permission
    session_policy = {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Sid": "AllowApprovedOperation",
                "Effect": "Allow",
                "Action": ALLOWED_PERMISSION,
                "Resource": f"arn:aws:s3:::{BUCKET_NAME}/lab/*"
            }
        ]
    }

    # Issue temporary credentials
    try:
        sts_response = sts.assume_role(
            RoleArn=JIT_ROLE_ARN,
            RoleSessionName=session_name,
            DurationSeconds=SESSION_DURATION,
            Policy=json.dumps(session_policy)
        )

    except ClientError:
        # Fail closed: do not make the request reusable
        table.update_item(
            Key={"request_id": request_id},
            UpdateExpression="SET #status = :failed",
            ConditionExpression="#status = :issuing",
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":failed": "FAILED",
                ":issuing": "ISSUING"
            }
        )

        return {
            "success": False,
            "error": "Temporary session issuance failed"
        }

    credentials = sts_response["Credentials"]

    expiration = int(
        credentials["Expiration"].timestamp()
    )

    # Store session metadata only, never credentials
    table.update_item(
        Key={"request_id": request_id},
        UpdateExpression=(
            "SET #status = :consumed, "
            "session_expires_at = :expiration, "
            "issuance_lambda_request_id = :invocation"
        ),
        ConditionExpression="#status = :issuing",
        ExpressionAttributeNames={
            "#status": "status"
        },
        ExpressionAttributeValues={
            ":consumed": "CONSUMED",
            ":issuing": "ISSUING",
            ":expiration": expiration,
            ":invocation": context.aws_request_id
        }
    )

    # Return credentials only to the authorized synchronous caller
    return {
        "success": True,
        "request_id": request_id,
        "status": "CONSUMED",
        "session_name": session_name,
        "credentials": {
            "AccessKeyId": credentials["AccessKeyId"],
            "SecretAccessKey": credentials["SecretAccessKey"],
            "SessionToken": credentials["SessionToken"],
            "Expiration": credentials["Expiration"].isoformat()
        }
    }
