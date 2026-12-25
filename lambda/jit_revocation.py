
import os
import time
import uuid
import json

import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")
iam = boto3.client("iam")

TABLE_NAME = os.environ["TABLE_NAME"]
JIT_ROLE_NAME = os.environ["JIT_ROLE_NAME"]

table = dynamodb.Table(TABLE_NAME)


def expire_requests():

    now = int(time.time())
    expired_count = 0

    scan_parameters = {}

    while True:

        response = table.scan(**scan_parameters)

        for item in response.get("Items", []):

            status = item.get("status")

            if status in ("PENDING", "APPROVED"):
                expiry_field = "expires_at"

            elif status == "CONSUMED":
                expiry_field = "session_expires_at"

            else:
                continue

            if int(item.get(expiry_field, now + 1)) > now:
                continue

            try:
                table.update_item(
                    Key={
                        "request_id": item["request_id"]
                    },
                    UpdateExpression=(
                        "SET #status = :expired, "
                        "expired_at = :now"
                    ),
                    ConditionExpression=(
                        "#status = :previous AND "
                        "#expiry <= :now"
                    ),
                    ExpressionAttributeNames={
                        "#status": "status",
                        "#expiry": expiry_field
                    },
                    ExpressionAttributeValues={
                        ":expired": "EXPIRED",
                        ":previous": status,
                        ":now": now
                    }
                )

                expired_count += 1

            except ClientError as error:
                if (
                    error.response["Error"]["Code"]
                    != "ConditionalCheckFailedException"
                ):
                    raise

        last_key = response.get("LastEvaluatedKey")

        if not last_key:
            break

        scan_parameters["ExclusiveStartKey"] = last_key

    return {
        "success": True,
        "expired_count": expired_count
    }


def revoke_session(request_id):

    try:
        request_id = str(uuid.UUID(request_id))
    except (ValueError, TypeError, AttributeError):
        return {
            "success": False,
            "error": "Invalid request ID"
        }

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

    if item.get("status") != "CONSUMED":
        return {
            "success": False,
            "error": "No active issued session"
        }

    now = int(time.time())

    if int(item["session_expires_at"]) <= now:
        return {
            "success": False,
            "error": "Session has already expired"
        }

    session_name = f"JIT-{request_id}"

    if item.get("session_name") != session_name:
        return {
            "success": False,
            "error": "Invalid session metadata"
        }

    role = iam.get_role(
        RoleName=JIT_ROLE_NAME
    )

    role_id = role["Role"]["RoleId"]

    # Target the specific assumed-role session
    session_user_id = f"{role_id}:{session_name}"

    revocation_policy = {
        "Version": "2012-10-17",
        "Statement": [
            {
                "Sid": "DenyRevokedSession",
                "Effect": "Deny",
                "Action": "*",
                "Resource": "*",
                "Condition": {
                    "StringEquals": {
                        "aws:userid": session_user_id
                    }
                }
            }
        ]
    }

    policy_name = f"ZTLab-Revoke-{request_id}"

    iam.put_role_policy(
        RoleName=JIT_ROLE_NAME,
        PolicyName=policy_name,
        PolicyDocument=json.dumps(revocation_policy)
    )

    try:
        table.update_item(
            Key={"request_id": request_id},
            UpdateExpression=(
                "SET #status = :revoked, "
                "revoked_at = :now, "
                "revocation_policy = :policy"
            ),
            ConditionExpression="#status = :consumed",
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":revoked": "REVOKED",
                ":consumed": "CONSUMED",
                ":now": now,
                ":policy": policy_name
            }
        )

    except ClientError as error:
        if (
            error.response["Error"]["Code"]
            == "ConditionalCheckFailedException"
        ):
            return {
                "success": False,
                "policy_installed": True,
                "error": "Request status changed during revocation"
            }

        raise

    return {
        "success": True,
        "request_id": request_id,
        "status": "REVOKED",
        "revoked_at": now,
        "policy_name": policy_name
    }


def lambda_handler(event, context):

    if not isinstance(event, dict):
        return {
            "success": False,
            "error": "Invalid event format"
        }

    action = event.get("action")

    if action == "EXPIRE":
        return expire_requests()

    if action == "REVOKE":
        return revoke_session(
            event.get("request_id", "")
        )

    return {
        "success": False,
        "error": "Invalid action"
    }
