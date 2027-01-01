#!/usr/bin/env python3
"""bench.py — runs the benchmarks and keeps the results, so that releases can be compared.

    python3 scripts/bench.py                 runs them and prints how they stand beside the last ones of this machine
    python3 scripts/bench.py --record        and writes them into docs/development/benchmarks.csv
    python3 scripts/bench.py --compare A B   two versions in that file, such as 0.7.0 and 0.8.0

Each benchmark counts with its fastest round of three runs: other work on the machine makes rounds slower, never faster. The load is noted
beside it. Only numbers of the same machine can be compared.
"""
import csv, datetime, os, platform, re, subprocess, sys

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
KEPT = "docs/development/benchmarks.csv"
FIELDS = ["date", "version", "commit", "machine", "load", "benchmark", "microseconds"]
UNIT = {"ns": 1e-3, "us": 1.0, "µs": 1.0, "ms": 1e3, "s": 1e6}


def machine():
    for line in open("/proc/cpuinfo", encoding="utf-8"):
        if line.startswith("model name"):
            return re.sub(r"\s*(with|w/).*", "", line.split(":")[1].strip())
    return platform.machine()


def run():
    """{benchmark: its fastest round in microseconds}, in their order."""
    best = {}
    for _ in range(3):
        said = subprocess.run(["cyrius", "bench", "tests"], capture_output=True, text=True, stdin=subprocess.DEVNULL)
        found = re.findall(r"^\s*(\w+): .*\(min=([\d.]+)(ns|us|µs|ms|s)\b", said.stdout, re.M)
        if said.returncode or not found:
            sys.exit(said.stdout[-2000:] + said.stderr[-2000:])
        for name, number, unit in found:
            took = float(number) * UNIT[unit]
            best[name] = min(took, best.get(name, took))
    return best


def kept():
    return list(csv.DictReader(open(KEPT, encoding="utf-8"))) if os.path.exists(KEPT) else []


def of(rows, version):
    return {r["benchmark"]: float(r["microseconds"]) for r in rows if r["version"] == version and r["machine"] == machine()}


def table(old, new, before, after):
    print(f"{'':24}{before:>12}{after:>12}   ms")
    for name, took in new.items():
        was = old.get(name)
        print(f"{name:24}{f'{was / 1e3:.2f}' if was else '-':>12}{took / 1e3:>12.2f}" + (f"   {100 * (took / was - 1):+.0f} %" if was else ""))


def main():
    rows = kept()
    if sys.argv[1:2] == ["--compare"] and len(sys.argv) == 4:
        return table(of(rows, sys.argv[2]), of(rows, sys.argv[3]), sys.argv[2], sys.argv[3])
    if sys.argv[1:] not in ([], ["--record"]):
        sys.exit(__doc__)
    version = open("VERSION", encoding="utf-8").read().strip()
    load = os.getloadavg()[0]
    new = run()
    others = [r["version"] for r in rows if r["machine"] == machine() and r["version"] != version]
    table(of(rows, others[-1]) if others else {}, new, others[-1] if others else "-", version)
    print(f"load {load:.0f} before, {os.getloadavg()[0]:.0f} after")
    if sys.argv[1:]:
        commit = subprocess.run(["git", "describe", "--always", "--dirty=+"], capture_output=True, text=True).stdout.strip()
        rows = [r for r in rows if not (r["version"] == version and r["machine"] == machine())]
        rows += [dict(zip(FIELDS, [datetime.date.today().isoformat(), version, commit, machine(), f"{load:.0f}", n, f"{t:.1f}"])) for n, t in new.items()]
        with open(KEPT, "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, FIELDS, lineterminator="\n")
            w.writeheader()
            w.writerows(rows)


if __name__ == "__main__":
    main()
