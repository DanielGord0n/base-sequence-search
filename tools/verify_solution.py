#!/usr/bin/env python3
"""verify_solution.py: verify solution files from the definition, in two independent ways.

File format (see results/solutions/): line 1 "n n+1 0", line 2 the signature (a b c d), then the four rows A, B (length n+1)
and C, D (length n); lines starting with '#' are ignored. A solution passes only if
  (1) its own recomputation finds every non-periodic autocorrelation sum N_A+N_B+N_C+N_D equal to zero at s = 1..n+1,
  (2) tools/verify_npaf.py, a separate program, agrees, and
  (3) lengths, +-1 entries and the row sums match the stated signature.
Usage: python3 tools/verify_solution.py FILE [FILE ...]      exit status 0 only if every file passes."""
import subprocess, sys
from pathlib import Path

def parse(path):
    rows = [l.split() for l in Path(path).read_text().splitlines() if l.strip() and not l.lstrip().startswith("#")]
    n, n1, _ = map(int, rows[0]); sig = tuple(map(int, rows[1])); seq = [list(map(int, r)) for r in rows[2:6]]
    return n, n1, sig, seq

def own_check(n, n1, sig, seq):
    a, b, c, d = seq
    if tuple(map(len, seq)) != (n1, n1, n, n): return "wrong lengths"
    if any(x not in (-1, 1) for s in seq for x in s): return "entries not +-1"
    if tuple(sum(s) for s in seq) != sig: return "row sums differ from the stated signature"
    for s in range(1, n1 + 1):
        t = sum(x[i] * x[i + s] for x in seq for i in range(len(x) - s))
        if t != 0: return f"autocorrelation sum is {t}, not 0, at shift {s}"
    return None

def other_check(seq):
    here = Path(__file__).with_name("verify_npaf.py")
    # "--A=..." rather than "--A ...": a row can start with -1, which would otherwise be read as an option
    cmd = [sys.executable, "-I", str(here)] + [f"--{k}=" + ",".join(map(str, s)) for k, s in zip("ABCD", seq)]
    r = subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    return r.returncode == 0 and "PASS" in r.stdout, (r.stdout.strip().splitlines() or [""])[-1]

def main(files):
    bad = 0
    for f in files:
        n, n1, sig, seq = parse(f)
        e = own_check(n, n1, sig, seq); ok, line = other_check(seq)
        good = e is None and ok
        print(f"{'PASS' if good else 'FAIL'}  BS({n1},{n})  signature {sig}  {Path(f).name}" + ("" if good else f"  [{e or ''} | verify_npaf: {line}]"))
        bad += not good
    return 1 if bad else 0

if __name__ == "__main__":
    if len(sys.argv) < 2: sys.exit(__doc__)
    sys.exit(main(sys.argv[1:]))
