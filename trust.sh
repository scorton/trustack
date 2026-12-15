#!/bin/sh
set -eu
export LC_ALL=C
unset CDPATH
root=$(cd -P "$(dirname "$0")" && pwd)
policy=$root/trust.policy

usage() {
    echo 'Usage: ./trust.sh [-p FILE] [validate | check ACTOR ACTION [EVIDENCE ...]]'
}
fail() {
    echo "$1" >&2
    exit 2
}

case ${1-} in
    -h|--help) usage; exit 0 ;;
    -p) [ "$#" -ge 2 ] || fail 'Missing policy path'
        policy=$2
        shift 2 ;;
esac
mode=${1-validate}
case $mode in
    validate)
        [ "$#" -le 1 ] || fail 'Unexpected validation arguments'
        for file in trust.md truststack.md agents.md; do
            [ -s "$root/$file" ] || fail "Missing or empty file: $file"
        done ;;
    check)
        [ "$#" -ge 3 ] || fail 'Expected actor and action'
        shift
        for token do
            case $token in
                ''|[!a-zA-Z0-9]*|*[!a-zA-Z0-9_.-]*) fail 'Invalid request identifier' ;;
            esac
        done ;;
    *) usage >&2; exit 2 ;;
esac
[ -f "$policy" ] && [ -r "$policy" ] || fail "Cannot read policy: $policy"

# Keep policy text and request data out of the awk program.
IFS=' '
result=$(awk -v mode="$mode" -v request="$*" '
function invalid(reason) {
    print "Policy line " NR ": " reason
    bad = 1
    exit 2
}
BEGIN {
    n = split(request, args, " ")
    for (i = 3; i <= n; i++) supplied[args[i]] = 1
}
{
    sub(/\r$/, "")
    if (!NF || $1 ~ /^#/) next
    if (NF < 3) invalid("expected actor, action and evidence")
    for (i = 1; i <= NF; i++)
        if ($i !~ /^[A-Za-z0-9][A-Za-z0-9_.-]*$/) invalid("invalid identifier")
    key = $1 SUBSEP $2
    if (seen[key]++) invalid("duplicate actor and action")
    count++
    for (i = 3; i <= NF; i++) {
        if (required[key, $i]++) invalid("duplicate evidence")
        if (key == (args[1] SUBSEP args[2]) && !($i in supplied))
            missing = missing " " $i
    }
}
END {
    if (bad) exit 2
    if (mode == "validate") print "OK rules=" (count + 0)
    else if (!((args[1] SUBSEP args[2]) in seen)) print "DENY no matching rule"
    else if (missing != "") print "DENY missing" missing
    else print "ALLOW"
}' < "$policy") || fail "${result:-Policy evaluation failed}"
case $result in
    ALLOW|'OK '*) echo "$result" ;;
    DENY*) echo "$result"; exit 1 ;;
    *) fail 'Unexpected evaluator output' ;;
esac
