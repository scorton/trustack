# Integrating Trustack

A trusted application authenticates the actor, selects the action and collects evidence for the current resource. It invokes Trustack with a policy under its control and enforces the result itself.

## Example shell integration

This example assumes the application has already verified the publisher session. It supplies the review result for the current report revision through a trusted variable.

```sh
set -- publisher publish_report signed_in
if [ "${review_verified:-no}" = yes ]; then
    set -- "$@" reviewed
fi

if ./trust.sh -p examples/demo.policy check "$@"; then
    echo 'Ready to publish'
else
    status=$?
    echo 'Publication stopped' >&2
    exit "$status"
fi
```

For deployment, use fixed paths for the script and policy, restrict writes to trusted maintainers and run with a trusted environment. Never let a requester choose the policy, supply raw evidence labels or control the review variable. Keep the checked revision unchanged through publication.

## Evaluation

Each invocation reads the policy locally. The evaluator checks the syntax and uniqueness of every rule before returning a decision. For an exact actor and action match, it lists missing facts in policy order. A successful decision applies only to that invocation.

The CLI stores no session, decision log or credentials. If you need an audit trail, record the decision, policy version and resource revision in the calling application. Limit access to diagnostic output because it can reveal required evidence.

## Composition

Keep three concerns independent: a human-readable description and machine-readable policy; the deterministic local evaluator; and application adapters that verify facts and enforce decisions. Agent frameworks, ScortonJS, MCP adapters and hosted APIs may call the evaluator from a trusted process. They are not required dependencies. Do not rely on an LLM to decide whether a policy matches.

AGENTS.md is development guidance only; neither Markdown file is interpreted as authorization. The runtime can operate with just trust.sh and a policy file.
