#!/bin/sh
set -eu
unset CDPATH
cd "$(dirname "$0")/.."
cli=$PWD/trust.sh
demo=$PWD/examples/demo.policy
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$tmp"
count=0
expect() {
    want=$1
    message=$2
    shift 2
    status=0
    actual=$("$cli" "$@" 2>&1) || status=$?
    if [ "$status" != "$want" ] || [ "$actual" != "$message" ]; then
        echo "Failed: $* (got $status $actual, expected $want $message)" >&2
        exit 1
    fi
    count=$((count + 1))
}
expect 0 'OK rules=2' -p "$demo" validate
expect 0 ALLOW -p "$demo" check publisher publish_report reviewed signed_in
expect 0 ALLOW -p "$demo" check reviewer read_report extra signed_in
expect 1 'DENY missing signed_in reviewed' -p "$demo" check publisher publish_report
expect 1 'DENY missing reviewed' -p "$demo" check publisher publish_report signed_in signed_in
expect 1 'DENY no matching rule' -p "$demo" check Reviewer read_report signed_in
expect 1 'DENY no matching rule' -p "$demo" check reviewer publish_report signed_in reviewed
expect 2 'Invalid request identifier' -p "$demo" check reviewer read_report 'signed_in reviewed'
expect 2 'Invalid request identifier' check '' read_report
expect 2 'Expected actor and action' check actor
expect 2 'Cannot read policy: absent' -p absent validate
: > policy
expect 1 'DENY no matching rule' -p policy check a b c
printf 'a b c\na b d\n' > policy
expect 2 'Policy line 2: duplicate actor and action' -p policy check a b c
printf 'a b c\nx y\n' > policy
expect 2 'Policy line 2: expected actor, action and evidence' -p policy check a b c
echo 'a b c c' > policy
expect 2 'Policy line 1: duplicate evidence' -p policy validate
echo 'a * c' > policy
expect 2 'Policy line 1: invalid identifier' -p policy validate
printf ' # notes\r\n\na\tb c\r\n' > 'my policy'
expect 0 ALLOW -p 'my policy' check a b c
# The two-file runtime must validate and evaluate without documentation.
mkdir standalone
cp "$cli" standalone/trust.sh
printf 'a b c\n' > standalone/trust.policy
cli=$PWD/standalone/trust.sh
expect 0 'OK rules=1' validate
expect 0 ALLOW check a b c
expect 1 'DENY missing c' check a b
echo "$count tests passed"
