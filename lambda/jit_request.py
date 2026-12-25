
import os
import time
import uuid

import boto3

dynamodb = boto3.resource("dynamodb")

TABLE_NAME = os.environ["TABLE_NAME"]
table = dynamodb.Table(TABLE_NAME)

ALLOWED_PERMISSION = "s3:DeleteObject"
SESSION_DURATION = 900
REQUEST_VALIDITY = 1800
RETENTION_PERIOD = 7 * 24 * 60 * 60

# Fixed laboratory identity.
# Invocation must be restricted to the Developer role.
REQUESTER = "ZTLab-DeveloperRole"


def lambda_handler(event, context):

    if not isinstance(event, dict):
        return {
            "success": False,
            "error": "Invalid request format"
        }

    justification = event.get("justification", "")
    permission = event.get("permission", "")
    duration = event.get("duration_seconds", 900)

    if not isinstance(justification, str):
        return {
            "success": False,
            "error": "Invalid justification"
        }

    justification = justification.strip()

    if not 10 <= len(justification) <= 500:
        return {
            "success": False,
            "error": "Justification must contain 10 to 500 characters"
        }

    if permission != ALLOWED_PERMISSION:
        return {
            "success": False,
            "error": "Requested permission is not allowed"
        }

    if type(duration) is not int or duration != SESSION_DURATION:
        return {
            "success": False,
            "error": "Only 900-second sessions are allowed"
        }

    now = int(time.time())
    request_id = str(uuid.uuid4())

    item = {
        "request_id": request_id,
        "requester": REQUESTER,
        "requested_permission": permission,
        "justification": justification,
        "duration_seconds": duration,
        "status": "PENDING",
        "created_at": now,
        "request_lambda_request_id": context.aws_request_id,
        "expires_at": now + REQUEST_VALIDITY,
        "ttl": now + RETENTION_PERIOD
    }

    table.put_item(
        Item=item,
        ConditionExpression="attribute_not_exists(request_id)"
    )

    return {
        "success": True,
        "request_id": request_id,
        "status": "PENDING",
        "duration_seconds": duration,
        "expires_at": item["expires_at"]
    }
