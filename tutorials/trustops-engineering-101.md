# TrustOps Engineering 101 — My first policy decision

**Level:** Beginner · **Duration:** 30 minutes · **Requirements:** Git, POSIX `sh`, `awk`.

## Learning goal

TrustOps starts with one question: **Before an application or AI agent acts, what verified facts prove it is permitted?**

Trustack is the policy decision component. It accepts an actor, an action and evidence labels and answers `ALLOW` or `DENY`. The caller must authenticate actors, verify evidence for the specific resource, and enforce the decision.

## 1. Get started (5 min)

```sh
git clone https://github.com/scorton/trustack.git
cd trustack
./trust.sh
# OK rules=0
```

The default `trust.policy` grants no permissions. Use a local checkout; no API key or package installation is required.

## 2. Read your first rule (5 min)

`examples/demo.policy` contains:

```text
reviewer read_report signed_in
publisher publish_report signed_in reviewed
```

Each line means: `ACTOR ACTION REQUIRED_EVIDENCE...`. All evidence labels are required.

Try:

```sh
./trust.sh -p examples/demo.policy check publisher publish_report signed_in
# DENY missing reviewed

./trust.sh -p examples/demo.policy check publisher publish_report signed_in reviewed
# ALLOW
```

**Discussion:** Why does the first attempt fail? Who verifies that a report was actually reviewed?

## 3. Write a payment policy (10 min)

Create `payment.policy`:

```text
# Fictional training example only
finance_agent read_invoice authenticated
finance_agent prepare_payment authenticated
finance_manager approve_payment authenticated invoice_verified
```

Validate and test:

```sh
./trust.sh -p payment.policy validate
# OK rules=3

./trust.sh -p payment.policy check finance_agent approve_payment authenticated
# DENY no matching rule

./trust.sh -p payment.policy check finance_manager approve_payment authenticated invoice_verified
# ALLOW
```

**Exercise:** Remove `invoice_verified` from the last command and explain the denial. Add a `reviewed` evidence requirement to the approval rule and validate again.

## 4. Enforce the decision (5 min)

A caller should execute an action only when the check exits with status 0:

```sh
if ./trust.sh -p payment.policy check finance_manager approve_payment authenticated invoice_verified; then
  echo 'Authorized — demo only, no payment executed'
else
  echo 'Stopped by policy' >&2
  exit 1
fi
```

Exit codes: `0` allowed or successful validation; `1` denied; `2` invalid policy or request. **Fail closed** on every nonzero exit status.

These examples do not authenticate anyone and do not process money. In production, the trusted application must establish identity, verify evidence for the specific transaction, control who may edit the policy, and bind the decision to the exact resource/revision.

## 5. Check your knowledge (5 min)

1. What are the three inputs to a decision? **Actor, action and evidence.**
2. Does a matching rule alone permit an action? **No, every required evidence label must be supplied.**
3. Is `reviewed` proof that somebody reviewed the report? **No. The caller must independently verify it.**
4. What happens when no rule matches? **DENY.**
5. What does Trustack do after ALLOW? **Nothing by itself; the caller enforces the decision.**

## Takeaway

**TrustOps = verified context + explicit policy + enforced decision.**

Trustack is a local decision engine, not a risk scorer, authentication provider, evidence verifier or execution system. ScortonJS can integrate it into larger developer workflows, but those are separate components.

## Further reading

- [Trustack repository](https://github.com/scorton/trustack)
- [Policy syntax](../trust.md)
- [Integration and trust boundary](../truststack.md)
- [Development tests](../AGENTS.md)
- [ScortonJS](https://github.com/scorton/scortonjs)
