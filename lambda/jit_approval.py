
import os
import time
import uuid

import boto3
from botocore.exceptions import ClientError

dynamodb = boto3.resource("dynamodb")

TABLE_NAME = os.environ["TABLE_NAME"]
table = dynamodb.Table(TABLE_NAME)

# Fixed laboratory identity.
# Invocation must be restricted to the Approver role.
APPROVER = "ZTLab-ApproverRole"
REQUESTER = "ZTLab-DeveloperRole"

ALLOWED_DECISIONS = {
    "APPROVE": "APPROVED",
    "REJECT": "REJECTED"
}


def lambda_handler(event, context):

    if not isinstance(event, dict):
        return {
            "success": False,
            "error": "Invalid request format"
        }

    request_id = event.get("request_id", "")
    decision = event.get("decision", "")

    # Validate request identifier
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

    # Validate requested operation
    if not isinstance(decision, str):
        return {
            "success": False,
            "error": "Invalid decision"
        }

    decision = decision.strip().upper()

    if decision not in ("GET", "APPROVE", "REJECT"):
        return {
            "success": False,
            "error": "Invalid decision"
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

    # Read-only consultation
    if decision == "GET":
        return {
            "success": True,
            "request_id": request_id,
            "requester": item["requester"],
            "permission": item["requested_permission"],
            "justification": item["justification"],
            "duration_seconds": int(item["duration_seconds"]),
            "status": item["status"],
            "expires_at": int(item["expires_at"])
        }

    now = int(time.time())

    if item.get("requester") != REQUESTER:
        return {
            "success": False,
            "error": "Unauthorized requester"
        }

    # Check request expiration
    if int(item["expires_at"]) <= now:
        return {
            "success": False,
            "error": "Request has expired"
        }

    # Only pending requests can be processed
    if item["status"] != "PENDING":
        return {
            "success": False,
            "error": "Request is not pending"
        }

    new_status = ALLOWED_DECISIONS[decision]

    # Atomically record the decision
    try:
        table.update_item(
            Key={"request_id": request_id},
            UpdateExpression=(
                "SET #status = :new_status, "
                "decided_by = :approver, "
                "decided_at = :now, "
                "decision_lambda_request_id = :invocation"
            ),
            ConditionExpression=(
                "attribute_exists(request_id) AND "
                "#status = :pending AND "
                "expires_at > :now AND "
                "requester = :requester"
            ),
            ExpressionAttributeNames={
                "#status": "status"
            },
            ExpressionAttributeValues={
                ":new_status": new_status,
                ":pending": "PENDING",
                ":approver": APPROVER,
                ":requester": REQUESTER,
                ":invocation": context.aws_request_id,
                ":now": now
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

    return {
        "success": True,
        "request_id": request_id,
        "status": new_status,
        "decided_by": APPROVER,
        "decided_at": now
    }
