# Development guide

Keep the runtime compatible with POSIX sh and awk. The test runner also uses mktemp. Run these commands from the repository root.

```sh
sh -n trust.sh
sh -n tests/run.sh
./trust.sh
./tests/run.sh
```

Use temporary policies for tests. Keep fictional grants in examples/demo.policy and leave trust.policy empty of grants. When changing the evaluator, cover allowed, denied and invalid requests and check both output and exit status. Update the [policy format](trust.md) and [integration guide](truststack.md) when behavior changes.
