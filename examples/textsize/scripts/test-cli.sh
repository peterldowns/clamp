#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

expect() {
    expected=$1
    shift
    actual=$("$@")
    if [ "$actual" != "$expected" ]; then
        printf 'expected %s, got %s from %s\n' "$expected" "$actual" "$*" >&2
        exit 1
    fi
}

expect 6 ./bin/textsize 'café 🩸'
expect 10 ./bin/textsize --bytes 'café 🩸'
expect 10 ./bin/textsize bytes 'café 🩸'
expect 3 ./bin/textsize words 'one  two three'
expect 'Bytes: 10
Code points: 6
Words: 2' ./bin/textsize stats 'café 🩸'
expect '{"bytes":10,"code_points":6,"words":2}' ./bin/textsize stats --format json 'café 🩸'
expect 3 ./bin/textsize inspect words 'one two three'
expect '{"bytes":10,"code_points":6,"words":2}' ./bin/textsize inspect stats --format json 'café 🩸'
expect 4 ./bin/textsize -- help
# Log lines go to stderr in the chosen format, whichever side of the command the options are on.
expect 'Bytes: 10
Code points: 6
Words: 2' ./bin/textsize --log-level info --log-format json stats 'café 🩸' 2> "$tmp/log"
grep -Fq '"msg":"measured text","fields":{"bytes":10,"code_points":6,"words":2}' "$tmp/log"
expect 10 ./bin/textsize bytes 'café 🩸' --log-level info 2> "$tmp/log"
grep -Fq 'INFO  measured text bytes=10' "$tmp/log"
expect 6 ./bin/textsize 'café 🩸' 2> "$tmp/log"
[ ! -s "$tmp/log" ]

if commit=$(git rev-parse --short=12 HEAD 2>/dev/null); then
    if [ -n "$(git status --porcelain)" ]; then
        commit="$commit.dirty"
    fi
else
    commit=unknown
fi
expect "0.1.0+commit.$commit" ./bin/textsize --version
./bin/textsize guide > "$tmp/guide-overview"
./bin/textsize guide overview > "$tmp/guide-explicit"
cmp "$tmp/guide-overview" "$tmp/guide-explicit"
grep -Fq '# Getting started with textsize' "$tmp/guide-overview"
./bin/textsize guide list > "$tmp/guide-list"
grep -Fq 'measurements  Understand bytes' "$tmp/guide-list"
./bin/textsize guide measurements > "$tmp/guide-card"
grep -Fq '# Measurements' "$tmp/guide-card"
cp ./bin/textsize "$tmp/textsize"
(cd "$tmp" && ./textsize guide measurements > standalone-guide)
cmp "$tmp/guide-card" "$tmp/standalone-guide"

./bin/textsize > "$tmp/root-help"
./bin/textsize --help > "$tmp/root-flag"
cmp "$tmp/root-help" "$tmp/root-flag"
./bin/textsize help > "$tmp/root-help-command"
cmp "$tmp/root-help" "$tmp/root-help-command"
grep -Fq 'textsize --bytes' "$tmp/root-help"
if grep -Fq 'textsize inspect stats' "$tmp/root-help"; then exit 1; fi
grep -Fq 'Docs: file://' "$tmp/root-help"
case $(sed -n '1p' "$tmp/root-help") in 'Docs: file://'*) ;; *) exit 1 ;; esac
expect "Version: 0.1.0+commit.$commit" sed -n '2p' "$tmp/root-help"

./bin/textsize help bytes > "$tmp/help"
./bin/textsize bytes --help > "$tmp/help-flag"
cmp "$tmp/help" "$tmp/help-flag"
grep -Fq "textsize bytes 'café 🩸'" "$tmp/help"
if grep -Eq '^(Docs|Version):' "$tmp/help"; then exit 1; fi
./bin/textsize help stats > "$tmp/stats-help"
./bin/textsize stats --help > "$tmp/stats-help-flag"
cmp "$tmp/stats-help" "$tmp/stats-help-flag"
grep -Fq '[possible values: text, json]' "$tmp/stats-help"
./bin/textsize help inspect > "$tmp/inspect-help"
./bin/textsize inspect --help > "$tmp/inspect-help-flag"
cmp "$tmp/inspect-help" "$tmp/inspect-help-flag"
grep -Fq "textsize inspect words 'one two three'" "$tmp/inspect-help"
grep -Fq "textsize inspect stats 'café 🩸'" "$tmp/inspect-help"
if grep -Fq 'textsize --bytes' "$tmp/inspect-help"; then exit 1; fi
./bin/textsize help inspect stats > "$tmp/nested-help"
./bin/textsize inspect stats --help > "$tmp/nested-help-flag"
cmp "$tmp/nested-help" "$tmp/nested-help-flag"
if grep -Eq '^(Docs|Version):' "$tmp/nested-help"; then exit 1; fi
grep -Fq "textsize inspect stats --format json 'café 🩸'" "$tmp/nested-help"
./bin/textsize completion --help > "$tmp/completion-help"
./bin/textsize help completion > "$tmp/help-completion"
cmp "$tmp/completion-help" "$tmp/help-completion"
if grep -Eq '^(Docs|Version):' "$tmp/completion-help"; then exit 1; fi
escape=$(printf '\033')
if grep -Fq "$escape" "$tmp/help"; then
    printf 'redirected help contains ANSI escape sequences\n' >&2
    exit 1
fi

status=0
./bin/textsize help missing > "$tmp/stdout" 2> "$tmp/stderr" || status=$?
[ "$status" -eq 2 ]
[ ! -s "$tmp/stdout" ]
grep -Fq "unknown command 'missing'" "$tmp/stderr"

status=0
./bin/textsize bytes --unknown > "$tmp/stdout" 2> "$tmp/stderr" || status=$?
[ "$status" -eq 2 ]
[ ! -s "$tmp/stdout" ]
grep -Fq -- '--unknown' "$tmp/stderr"
if grep -Fq 'tip:' "$tmp/stderr"; then exit 1; fi

status=0
./bin/textsize stats --format invalid 'hi' > "$tmp/stdout" 2> "$tmp/stderr" || status=$?
[ "$status" -eq 2 ]
[ ! -s "$tmp/stdout" ]
grep -Fq 'expected one of: text, json' "$tmp/stderr"

for shell in bash zsh fish; do
    ./bin/textsize completion "$shell" > "$tmp/$shell"
    ./bin/textsize --completions "$shell" > "$tmp/$shell-flag"
    cmp "$tmp/$shell" "$tmp/$shell-flag"
    grep -Fq "__complete $shell" "$tmp/$shell"
    if grep -Eq 'stats|inspect|json|--format' "$tmp/$shell"; then
        printf 'bootstrap script for %s contains application candidates\n' "$shell" >&2
        exit 1
    fi
    if grep -Fq "$escape" "$tmp/$shell"; then
        printf 'completion script for %s contains ANSI escape sequences\n' "$shell" >&2
        exit 1
    fi
    ./bin/textsize __complete "$shell" > "$tmp/$shell-native"
    grep -Fq 'inspect' "$tmp/$shell-native"
    grep -Fq 'json' "$tmp/$shell-native"
done

if command -v bash >/dev/null 2>&1; then
    bash --noprofile --norc -s "$tmp/bash" <<'BASH'
source "$1"
COMP_WORDS=(./bin/textsize ins)
COMP_CWORD=1
__clamp_textsize
[[ "${COMPREPLY[*]}" == inspect ]] || exit 1
COMP_WORDS=(./bin/textsize inspect st)
COMP_CWORD=2
__clamp_textsize
[[ "${COMPREPLY[*]}" == stats ]] || exit 1
COMP_WORDS=(./bin/textsize inspect -)
COMP_CWORD=2
__clamp_textsize
[[ "${COMPREPLY[*]}" == "--log-level --log-format -h --help" ]] || exit 1
COMP_WORDS=(./bin/textsize inspect --)
COMP_CWORD=2
__clamp_textsize
[[ "${COMPREPLY[*]}" == "--log-level --log-format --help" ]] || exit 1
COMP_WORDS=(./bin/textsize --log-format json st)
COMP_CWORD=3
__clamp_textsize
[[ "${COMPREPLY[*]}" == stats ]] || exit 1
COMP_WORDS=(./bin/textsize completion zsh --log-format j)
COMP_CWORD=4
__clamp_textsize
[[ "${COMPREPLY[*]}" == json ]] || exit 1
COMP_WORDS=(./bin/textsize inspect stats --format j)
COMP_CWORD=4
__clamp_textsize
[[ "${COMPREPLY[*]}" == json ]] || exit 1
COMP_WORDS=(./bin/textsize guide mea)
COMP_CWORD=2
__clamp_textsize
[[ "${COMPREPLY[*]}" == measurements ]] || exit 1
COMP_WORDS=(./bin/textsize completion z)
COMP_CWORD=2
__clamp_textsize
[[ "${COMPREPLY[*]}" == zsh ]]
BASH
fi
