# TrustOps 101 — Build a micropayment agent with Trustack and Lago

**Beginner · 45 minutes · Python 3 and POSIX sh/awk**

An agent requests a paid API call. Trustack checks its permission; a trusted caller reserves the budget, executes the service only if allowed, and records an event compatible with Lago usage billing.

Lago is the metering and billing layer, not a payment authorization engine. The local example is an offline simulation: it neither calls a paid service nor creates an invoice or payment.

## 1. Run the lab

From the repository root:

```sh
python3 examples/lago_micropayment/agent.py
```

The per-run fictional budget is 10 cents and each successful call costs 4 cents. Expected decisions: ALLOW (6 cents left), ALLOW (2 cents left), DENY (2 cents left). Only successful simulated calls produce Lago-shaped event records.

## 2. Read the policy

See [trust.policy](../examples/lago_micropayment/trust.policy).

```text
research_agent call_paid_api authenticated service_allowed budget_reserved
```

The application supplies the actor and evidence, not the agent. In this example authentication and service identity are trusted classroom fixtures. The remaining balance is reserved before checking, and released when Trustack denies. No network or API key is needed.

Try an unknown action:

```sh
python3 examples/lago_micropayment/agent.py transfer_money call_paid_api
```

The transfer is denied; the API call is allowed.

## 3. Connect the billing layer (optional, dedicated test environment only)

In Lago configure a fictional customer, active subscription with an external ID, a count billable metric with code `agent_api_call`, and a standard per-unit charge of EUR 0.04 on the test plan. Ensure no payment provider or live collection is enabled. Do not send events for denied or failed calls.

Each successful simulated call prints a nested event containing a transaction ID, subscription ID, metric code and Unix timestamp. To test Lago independently, use a test-only API key and a test-only subscription. Save an allowed event as an object of the form `{"event": {...}}` in a file named event.json; replace the demo subscription ID with its existing test equivalent before the first send.

```sh
curl --fail-with-body --request POST "$LAGO_URL/api/v1/events" \
  --header "Authorization: Bearer $LAGO_API_KEY" \
  --header "Content-Type: application/json" \
  --data-binary @event.json
```

Keep the transaction ID, timestamp, subscription, and payload unchanged on retry. Inspect the event and invoice preview in your Lago test account. This is a usage event, not an instruction to transfer funds. Never expose the API key to the agent.

See [Lago developer API](https://getlago.com/developers) and [Lago CLI idempotency guidance](https://github.com/getlago/lago-cli).

## 4. Exercise

- Change the simulated budget to 20 cents. Predict how many calls succeed.
- Remove budget_reserved from the evidence but not the policy. Explain why the call is denied.
- Request an unknown action. Verify that no event is produced.

## 5. Production boundary

The lab has an in-memory, sequential budget that resets each run; it does not verify identities, fetch Lago balances, or persist records. For production use a trusted backend, authenticate agents, derive prices from a verified catalog, enforce currency and resource scope, reserve funds atomically across concurrent workers in durable storage, persist a stable action ID and timestamp, reconcile execution and metering through an outbox, verify webhooks, and enforce human approval for higher-risk actions. Lago balance refresh can lag; a read alone is not an atomic authorization or reservation. Never equate a usage-event acknowledgement with settled payment.

**TrustOps = verified context + explicit policy + enforced decision + traceable outcome.**
