# Writing a trust policy

Use one rule per line in a plain text file. Separate fields with spaces or tabs.

```text
# actor action required_evidence ...
reviewer read_report signed_in
publisher publish_report signed_in reviewed
```

Identifiers are case-sensitive. Start with an ASCII letter or digit and use only ASCII letters, digits, dots, underscores or hyphens thereafter. Blank lines and lines whose first nonblank character is `#` are ignored. Inline comments and wildcards are unsupported.

Each actor and action pair can appear once. List at least one evidence label and use each label only once per rule. Every listed label is required. Request labels may arrive in any order. Additional labels and repeated labels do not change the result.

| Actor | Action | Verified facts | Decision |
| --- | --- | --- | --- |
| reviewer | read_report | signed_in | Allow |
| reviewer | publish_report | signed_in, reviewed | Deny because the actor has no matching rule |
| publisher | publish_report | signed_in | Deny because review is missing |
| publisher | publish_report | signed_in, reviewed | Allow |

An empty policy denies every request. Any malformed rule invalidates the entire file, even after a matching rule. Run `./trust.sh -p examples/demo.policy validate` to see the rule count. When validation fails, fix the reported line and run again.

Before adding a rule, identify who verifies each fact, which resource it applies to and when it expires. Omit a fact if you cannot verify it. Use labels only and keep credentials out of arguments and policy files.
