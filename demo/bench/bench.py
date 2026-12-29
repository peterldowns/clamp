#!/usr/bin/env python3
"""Compare the same CLI across libraries: startup (spawn to exit) and binary size.

Runs are interleaved in a random order each round so drift hits every entry equally.
Usage: bench.py [rounds] [--json]
"""
import json, os, random, statistics, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parent
PY = sys.executable
os.environ["PYTHONPATH"] = str(ROOT / "click/vendor")
ENTRIES = {
    "clamp": [str(ROOT.parent / "bin/textsize")],
    "cobra": [str(ROOT / "cobra/textsize")],
    "kong": [str(ROOT / "kong/textsize")],
    "clap": [str(ROOT / "clap/target/release/textsize")],
    "argh": [str(ROOT / "argh/target/release/textsize")],
    "usage-rs": [str(ROOT / "usage-rs/target/release/textsize")],
    "argparse": [PY, str(ROOT / "argparse/textsize.py")],
    "click": [PY, str(ROOT / "click/textsize.py")],
}
ARGS = ["stats", "--format", "json", "café 🩸"]
WANT = b'{"bytes":10,"code_points":6,"words":2}\n'


def spawn(argv, actions):
    start = time.perf_counter_ns()
    pid = os.posix_spawn(argv[0], argv, os.environ, file_actions=actions)
    _, status = os.waitpid(pid, 0)
    elapsed = time.perf_counter_ns() - start
    assert status == 0, argv
    return elapsed / 1e6


def main():
    import subprocess
    rounds = int(next((a for a in sys.argv[1:] if a.isdigit()), 300))
    for name, cmd in ENTRIES.items():
        got = subprocess.run(cmd + ARGS, capture_output=True, check=True).stdout
        assert got == WANT, (name, got)
    null = os.open(os.devnull, os.O_WRONLY)
    actions = [(os.POSIX_SPAWN_DUP2, null, 1)]
    times = {n: [] for n in ENTRIES}
    order = list(ENTRIES)
    for i in range(rounds + 20):
        random.shuffle(order)
        for name in order:
            ms = spawn(ENTRIES[name] + ARGS, actions)
            if i >= 20:  # warm-up rounds
                times[name].append(ms)
    rows = {}
    for name, ts in times.items():
        ts.sort()
        interpreted = ENTRIES[name][0] == PY
        rows[name] = {
            "median_ms": round(statistics.median(ts), 3),
            "p10_ms": round(ts[len(ts) // 10], 3),
            "p90_ms": round(ts[len(ts) * 9 // 10], 3),
            "size_bytes": None if interpreted else os.path.getsize(ENTRIES[name][0]),
        }
    if "--json" in sys.argv:
        print(json.dumps({"rounds": rounds, "args": ARGS, "results": rows}, indent=2))
        return
    print(f"{'library':10} {'median':>9} {'p10':>9} {'p90':>9} {'binary':>11}")
    for name, r in sorted(rows.items(), key=lambda kv: kv[1]["median_ms"]):
        size = f"{r['size_bytes'] / 1e6:.2f} MB" if r["size_bytes"] else "interpreter"
        print(f"{name:10} {r['median_ms']:6.2f} ms {r['p10_ms']:6.2f} ms {r['p90_ms']:6.2f} ms {size:>11}")


main()
