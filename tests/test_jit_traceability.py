import importlib.util
import os
import sys
import unittest
from datetime import datetime, timezone
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch


class JitTraceabilityTests(unittest.TestCase):
    def setUp(self):
        self.table = Mock()
        self.sts = Mock()
        boto3 = SimpleNamespace(
            resource=lambda service: SimpleNamespace(Table=lambda name: self.table),
            client=lambda service: self.sts,
        )
        self.client_error = type("ClientError", (Exception,), {})
        modules = {
            "boto3": boto3,
            "botocore.exceptions": SimpleNamespace(ClientError=self.client_error),
        }
        settings = {
            "TABLE_NAME": "test",
            "JIT_ROLE_ARN": "test-role",
            "BUCKET_NAME": "test-bucket",
        }
        with patch.dict(sys.modules, modules), patch.dict(os.environ, settings):
            self.request = self.load_handler("jit_request")
            self.approval = self.load_handler("jit_approval")
            self.broker = self.load_handler("jit_broker")

    @staticmethod
    def load_handler(name):
        path = Path(__file__).resolve().parents[1] / "lambda" / f"{name}.py"
        spec = importlib.util.spec_from_file_location(name, path)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module

    def create_request(self):
        result = self.request.lambda_handler(
            {
                "permission": "s3:DeleteObject",
                "justification": "Validate JIT request traceability",
                "requester": "ignored-client-value",
            },
            SimpleNamespace(aws_request_id="request-execution"),
        )
        item = self.table.put_item.call_args.kwargs["Item"].copy()
        self.assertEqual(result["request_id"], item["request_id"])
        return item

    def test_request_decision_and_issuance_can_be_correlated(self):
        item = self.create_request()
        self.assertEqual(item["requester"], self.approval.REQUESTER)
        self.assertEqual(item["request_lambda_request_id"], "request-execution")
        self.table.get_item.return_value = {"Item": item}

        decision = self.approval.lambda_handler(
            {"request_id": item["request_id"], "decision": "APPROVE"},
            SimpleNamespace(aws_request_id="approval-execution"),
        )
        self.assertEqual(decision["status"], "APPROVED")
        update = self.table.update_item.call_args.kwargs
        self.assertEqual(update["Key"], {"request_id": item["request_id"]})
        self.assertIn("requester = :requester", update["ConditionExpression"])
        self.assertIn("decision_lambda_request_id = :invocation", update["UpdateExpression"])
        self.assertEqual(
            update["ExpressionAttributeValues"][":invocation"], "approval-execution"
        )

        # An approved record created before the new fields remains redeemable.
        item.pop("request_lambda_request_id")
        item.update(status=decision["status"], decided_by=decision["decided_by"])
        self.sts.assume_role.return_value = {
            "Credentials": {
                "AccessKeyId": "mock-access-key",
                "SecretAccessKey": "mock-secret-key",
                "SessionToken": "mock-session-token",
                "Expiration": datetime(2030, 1, 1, tzinfo=timezone.utc),
            }
        }
        result = self.broker.lambda_handler(
            {"request_id": item["request_id"]},
            SimpleNamespace(aws_request_id="broker-execution"),
        )
        self.assertEqual(result["status"], "CONSUMED")
        self.assertEqual(result["session_name"], f"JIT-{item['request_id']}")
        self.sts.assume_role.assert_called_once()
        update = self.table.update_item.call_args.kwargs
        self.assertEqual(update["Key"], {"request_id": item["request_id"]})
        self.assertIn("issuance_lambda_request_id = :invocation", update["UpdateExpression"])
        self.assertEqual(
            update["ExpressionAttributeValues"][":invocation"], "broker-execution"
        )
        for credential in ("mock-access-key", "mock-secret-key", "mock-session-token"):
            self.assertNotIn(credential, repr(self.table.mock_calls))

    def test_approval_and_rejection_require_the_developer_role(self):
        item = self.create_request()
        for requester in (None, self.approval.APPROVER, "unexpected-role"):
            for decision in ("APPROVE", "REJECT"):
                with self.subTest(requester=requester, decision=decision):
                    self.table.get_item.return_value = {
                        "Item": dict(item, requester=requester)
                    }
                    result = self.approval.lambda_handler(
                        {"request_id": item["request_id"], "decision": decision},
                        SimpleNamespace(aws_request_id="approval-execution"),
                    )
                    self.assertEqual(result["error"], "Unauthorized requester")
        self.table.update_item.assert_not_called()
