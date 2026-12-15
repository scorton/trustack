# Trustack

Trustack answers a local policy question. Given an actor, an action and a set of verified facts, does the policy allow the action?

Run it from a checkout with POSIX sh and awk. No installation or network connection is required.

## Try a decision

```sh
./trust.sh
# OK rules=0

./trust.sh -p examples/demo.policy check publisher publish_report signed_in
# DENY missing reviewed

./trust.sh -p examples/demo.policy check publisher publish_report signed_in reviewed
# ALLOW
```

The example uses a fictional report publisher. The default [trust.policy](trust.policy) grants no permissions. To try your own rules, save a copy of the demo and edit it, then run `./trust.sh -p my.policy validate`.

## Commands

```text
./trust.sh [-p FILE] [validate]
./trust.sh [-p FILE] check ACTOR ACTION [EVIDENCE ...]
./trust.sh --help
```

With no command, Trustack validates the policy and checks that the three project guides are present and nonempty. The default policy lives beside the script. Relative paths after `-p` resolve from your working directory.

| Exit | Meaning |
| --- | --- |
| 0 | Check allowed, validation passed or help displayed |
| 1 | Check denied because a rule or evidence was missing |
| 2 | Invalid request, invalid policy or file error |

Decisions go to stdout and errors go to stderr. Only proceed on a successful `check`. Treat every other status, including shell failures, as a stop.

**Trust boundary** — Callers supply all facts, including the actor. Anyone can type `reviewed`. The caller must independently verify that a review applies to the specific report before passing that label.

- [Write a policy](trust.md)
- [Integrate the CLI](truststack.md)
- [Develop and test](agents.md)
