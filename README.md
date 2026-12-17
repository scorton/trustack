# Trustack

**Trust before action.**

Trustack is a lightweight, local policy evaluator for TrustOps Engineering. It answers a single question: may this actor perform this action given these verified facts?

No package manager, LLM, database or network service is required. Just POSIX sh and awk.

## Get started in 60 seconds

```sh
git clone https://github.com/scorton/trustack.git
cd trustack
./trust.sh
# OK rules=0

./trust.sh -p examples/demo.policy check publisher publish_report signed_in
# DENY missing reviewed

./trust.sh -p examples/demo.policy check publisher publish_report signed_in reviewed
# ALLOW
```

## Three simple layers

| Layer | File | Purpose |
| --- | --- | --- |
| Define | [trust.md](trust.md) / [trust.policy](trust.policy) | Describe the rules, then express them as machine-readable text. |
| Evaluate | [trust.sh](trust.sh) | Check actor, action and evidence against a policy. |
| Integrate | [truststack.md](truststack.md) | Verify identity and facts, enforce decisions and retain an audit trail in the caller. |

```text
Actor + Action + Verified Evidence
              |
        trust.policy
              |
           trust.sh
              |
          ALLOW / DENY
              |
     Caller enforces decision
```

The default policy grants nothing. A fictional policy can be as short as:

```text
publisher publish_report signed_in reviewed
```

## CLI

```text
./trust.sh [-p FILE] [validate]
./trust.sh [-p FILE] check ACTOR ACTION [EVIDENCE ...]
./trust.sh --help
```

| Exit | Meaning |
| --- | --- |
| 0 | Check allowed, validation passed or help displayed |
| 1 | Check denied |
| 2 | Invalid policy, request or file error |

Only proceed on a successful check. All nonzero exit statuses must stop the action. Decisions go to stdout; errors go to stderr. Relative policy paths resolve from your working directory.

## Learn and contribute

- [TrustOps Engineering 101](tutorials/trustops-engineering-101.md) — a 30-minute hands-on introduction.
- [Write a policy](trust.md)
- [Integrate Trustack](truststack.md)
- [Agent and contributor instructions](AGENTS.md)
- Run tests: `./tests/run.sh`

## Trust boundary

The caller must authenticate the actor and verify evidence for the exact resource and revision. Anyone can type `reviewed`; Trustack does not verify that fact itself. It is not an authentication service, risk scorer, transaction executor or audit log.

Trustack takes inspiration from [AGENTS.md](https://agents.md/) (predictable file conventions), [Hexamind](https://www.hexamind.ai/en/vision) (separate agent logic from shared infrastructure and models), and [Jamstack](https://jamstack.org/what-is-jamstack/) (decoupled, composable components). These are architectural inspirations, not dependencies or affiliations.
