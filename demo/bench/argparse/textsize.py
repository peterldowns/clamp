import argparse, json
def stats(t): return {"bytes": len(t.encode()), "code_points": len(t), "words": len(t.split())}
p = argparse.ArgumentParser(prog="textsize", description="Measure text.")
p.add_argument("--version", action="version", version="0.1.0")
s = p.add_subparsers(dest="cmd", required=True)
for n, h in (("bytes", "Count UTF-8 bytes."), ("words", "Count words separated by whitespace."), ("stats", "Show bytes, code points, and words together.")):
    q = s.add_parser(n, help=h)
    if n == "stats": q.add_argument("-f", "--format", choices=["text", "json"], default="text", help="Output format")
    q.add_argument("text", help="Text to measure")
a = p.parse_args(); r = stats(a.text)
if a.cmd == "stats":
    print(json.dumps(r, separators=(",", ":")) if a.format == "json" else "Bytes: {bytes}\nCode points: {code_points}\nWords: {words}".format(**r))
else: print(r[a.cmd])
