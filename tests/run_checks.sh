#!/bin/bash
# Self-test for the public release. Needs a C++17 compiler and Python 3. Heavy runs are NOT part of this: it checks that the
# solutions verify, the checksums match, the solver builds and a small search succeeds and verifies (seconds).
# Usage: bash tests/run_checks.sh [--full]     (from anywhere; --full adds the slow regression suite)
set -u
cd "$(dirname "$0")/.."
CXX=${CXX:-g++}
fail=0; ok() { echo "PASS  $1"; }; bad() { echo "FAIL  $1"; fail=1; }
W=$(mktemp -d); trap 'rm -rf "$W"' EXIT

# 1. every solution file verifies from the definition
python3 -I tools/verify_solution.py results/solutions/*.txt results/reference/*.txt > "$W/verify.txt" 2>&1 \
  && ok "all $(ls results/solutions/*.txt results/reference/*.txt | wc -l | tr -d ' ') solution and reference files verify" || { bad "solution verification"; cat "$W/verify.txt"; }

# 2. the manuscript's three records, named explicitly
for n in 45_44 46_45 47_46; do
  python3 -I tools/verify_solution.py results/solutions/champion_firsthit_bs$n.txt > "$W/r.txt" 2>&1 && ok "record BS($(echo $n | tr _ ,)) verifies" || { bad "record $n"; cat "$W/r.txt"; }
done

# 3. checksums of the released source files
shasum -a 256 -c SOURCE_SHA256SUMS --quiet 2>/dev/null > "$W/sums.txt" \
  || sha256sum -c SOURCE_SHA256SUMS --quiet > "$W/sums.txt" 2>&1 \
  && ok "SOURCE_SHA256SUMS matches" || { bad "SOURCE_SHA256SUMS"; head "$W/sums.txt"; }

# 4. build the solver and find a small base sequence, then verify it with the independent verifier
$CXX -O2 -std=c++17 -o "$W/wz_match" src/solver/wz_match.cpp > "$W/build.txt" 2>&1 && ok "wz_match builds" || { bad "wz_match build"; head -5 "$W/build.txt"; }
if [ -x "$W/wz_match" ]; then
  WZ_FIRSTHIT=1 WZ_FH_M6=1 "$W/wz_match" 10 5 1 4 0 > "$W/small.txt" 2>&1
  python3 -I tools/verify_npaf.py < "$W/small.txt" > "$W/small_v.txt" 2>&1 && grep -q PASS "$W/small_v.txt" \
    && ok "small search BS(11,10) found a solution and it verifies" || { bad "small search"; tail -3 "$W/small.txt"; tail -3 "$W/small_v.txt"; }
fi

# 5. regression suite (opt-in: it sweeps many small cases and can take a long time)
if [ "${1:-}" = "--full" ]; then
  for t in test_cd_prune test_orbit_q; do
    python3 tools/$t.py > "$W/$t.txt" 2>&1 && ok "$t" || { bad "$t"; tail -5 "$W/$t.txt"; }
  done
else
  echo "skipped  regression suite (slow); run: bash tests/run_checks.sh --full"
fi
echo; [ "$fail" = 0 ] && echo "ALL CHECKS PASSED" || echo "SOME CHECKS FAILED"; exit $fail
