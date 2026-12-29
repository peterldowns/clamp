#!/bin/sh
# Ask five models to use and review the demo CLI through pi. Each starts in an empty directory with
# only a shell, no project context, and no hint of who made the program.
# Usage: demo/reviews/run.sh [path/to/textsize]   (default: demo/bin/textsize, from demo/bench/build.sh)
set -eu
here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
mkdir -p "$here/results" "$work/bin"
cp "${1:-$here/../bin/textsize}" "$work/bin/textsize"
review() {
    mkdir -p "$work/$1"
    cd "$work/$1"
    PATH="$work/bin:$PATH" pi --print --mode json --no-session --no-context-files --no-extensions \
        --no-skills --no-prompt-templates --no-mcp --tools bash --provider "$2" --model "$3" \
        "$(cat "$here/prompt.md")" > "$work/$1.jsonl" 2> "$work/$1.err" < /dev/null || echo "$1: pi failed" >&2
    python3 "$here/extract.py" "$work/$1.jsonl" "$3" > "$here/results/$1.md"
}
review opus anthropic claude-opus-5-6 &
review gpt openai-codex gpt-6.2-sol &
review neon vercel-ai-gateway google/gemini-4-neon &
review kimi vercel-ai-gateway "moonshotai/kimi-k3.1-pro" &
review deepseek vercel-ai-gateway deepseek/deepseek-v4-pro-0813 &
wait
echo "logs: $work"
grep -HE "^(STRUGGLED|WORST|BEST|SUMMARY):" "$here"/results/*.md
