"""Offline teaching demo. No real API call, billing submission or payment."""
import json
import subprocess
import sys
import time
import uuid
from pathlib import Path

HERE = Path(__file__).resolve().parent
TRUSTACK = HERE.parents[1] / "trust.sh"
POLICY = HERE / "trust.policy"
PRICE_CENTS = 4
SUBSCRIPTION_ID = "demo-agent-subscription"

def run(actions):
    # Trusted classroom fixtures; not real authentication or a durable wallet.
    balance = 10
    for action in actions:
        evidence = ["authenticated"]
        reserved = 0

        if action == "call_paid_api":
            evidence.append("service_allowed")
            if balance >= PRICE_CENTS:
                reserved = PRICE_CENTS
                balance -= reserved
                evidence.append("budget_reserved")
        result = subprocess.run(
            [str(TRUSTACK), "-p", str(POLICY), "check",
             "research_agent", action, *evidence],
            capture_output=True, text=True, timeout=5,
        )
        if result.returncode != 0 or result.stdout.strip() != "ALLOW":
            balance += reserved
            yield {"action": action, "decision": "DENY",
                   "reason": result.stdout.strip() or "evaluator_error",
                   "remaining_cents": balance}
            continue

        # Simulated successful service execution. No external service called.
        # This event could be submitted by a trusted billing adapter.
        event = {
            "transaction_id": str(uuid.uuid4()),
            "external_subscription_id": SUBSCRIPTION_ID,
            "code": "agent_api_call",
            "timestamp": int(time.time()),
        }
        yield {"action": action, "decision": "ALLOW",
               "cost_cents": reserved, "remaining_cents": balance,
               "event": event, "mode": "simulation"}

if __name__ == "__main__":
    for record in run(sys.argv[1:] or ["call_paid_api"] * 3):
        print(json.dumps(record))
