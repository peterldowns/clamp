"""Turn a pi JSON event log into a readable record: the commands a model ran, then its review."""
import json
import sys

path, model = sys.argv[1], sys.argv[2]
commands, final = [], ""
for line in open(path, encoding="utf-8"):
    try:
        event = json.loads(line)
    except ValueError:
        continue
    if event.get("type") != "message_end" or event["message"].get("role") != "assistant":
        continue
    parts = event["message"].get("content", [])
    commands += [p["arguments"].get("command", "") for p in parts if p.get("type") == "toolCall"]
    text = "".join(p.get("text", "") for p in parts if p.get("type") == "text").strip()
    final = text or final
print(f"# {model}\n\n## Commands it ran\n")
for command in commands:
    print("```sh\n" + command.strip() + "\n```\n")
print("## Review\n\n" + final)
