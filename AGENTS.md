# AGENTS.md

## Project
Trustack is a small, local, model-agnostic policy evaluator for TrustOps Engineering. Keep the core dependency-free beyond POSIX sh and awk.

## Commands
```sh
sh -n trust.sh
sh -n tests/run.sh
./trust.sh
./tests/run.sh
```

## Invariants
- Default deny: the root trust.policy must grant no permissions.
- Only a successful check (exit 0) allows the caller to proceed.
- Validate the entire policy before deciding; invalid inputs stop execution.
- Evidence labels and actor identity must be independently verified by the calling application.
- Never put credentials or sensitive production evidence in policies, examples or logs.
- Keep output and exit statuses compatible. No network, LLM, database or extra runtime in the core.
- README is for humans; this file is contributor guidance, not a runtime policy.
- Place fictional examples in examples/. Update trust.md, truststack.md and tests when changing behavior.
