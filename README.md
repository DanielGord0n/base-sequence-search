# Base Sequence Search

[![checks](https://github.com/DanielGord0n/base-sequence-search/actions/workflows/checks.yml/badge.svg)](https://github.com/DanielGord0n/base-sequence-search/actions/workflows/checks.yml)

The code and results behind the first known base sequences **BS(45,44)**, **BS(46,45)** and **BS(47,46)**, found in October 2026
on Canada's national supercomputers.

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/img/bs47-light.svg">
  <img src="docs/img/bs47-dark.svg" width="100%" alt="BS(47,46) drawn as four rows of plus and minus ones">
</picture>

This is BS(47,46). Solid green squares are +1 and faint ones are −1. Slide a copy of each row along by any number of places, multiply
what lines up, and add it all together: the total is zero for every shift.

The base sequence conjecture says that BS(n+1,n) exists for every n. There's no known proof, so each length has to be settled by
finding an example. The unbroken list had reached BS(44,43); these three extend it to BS(47,46). They are the first known at
their lengths, not the longest base sequences known, since some much longer ones can be built from other sequences.

The paper is *New base sequences BS(45,44), BS(46,45) and BS(47,46): an update to the base sequence conjecture*, by Daniel Gordon
and Ilias Kotsireas. It has been submitted to a journal and hasn't been peer reviewed yet.

## Check it yourself

You need Python 3 and nothing else.

```bash
git clone https://github.com/DanielGord0n/base-sequence-search
cd base-sequence-search
python3 tools/verify_solution.py results/solutions/champion_firsthit_bs4[567]*.txt
```

```
PASS  BS(45,44)  signature (-9, -9, 0, 4)  champion_firsthit_bs45_44.txt
PASS  BS(46,45)  signature (-2, 12, 3, 5)  champion_firsthit_bs46_45.txt
PASS  BS(47,46)  signature (-1, -5, 4, 12)  champion_firsthit_bs47_46.txt
```

The script works out every total from the definition twice, once with its own code and once with `tools/verify_npaf.py`. It also
checks the lengths, the ±1 entries and the row sums. A solution passes only if both agree. To check all of them, use
`results/solutions/*.txt`.

## Results

BS(n+1,n) is four sequences A, B (length n+1) and C, D (length n) with entries ±1 whose non-periodic autocorrelations sum
to zero at every non-zero shift. Row-sum signature `(a,b,c,d)` satisfies a²+b²+c²+d² = 4n+2.

| Base sequence | Signature | Found on | Date | Time to hit | Solution file |
|---|---|---|---|---|---|
| **BS(45,44)** | (-9,-9,0,4) | Rorqual, job 22037999 | 1 Oct 2026 | 4.1 h | `results/solutions/champion_firsthit_bs45_44.txt` |
| **BS(46,45)** | (-2,12,3,5) | Fir, job 62598543 | 3 Oct 2026 | 10.9 h | `results/solutions/champion_firsthit_bs46_45.txt` |
| **BS(47,46)** | (-1,-5,4,12) | Fir, job 64146902 | 14 Oct 2026 | 8.3 h | `results/solutions/champion_firsthit_bs47_46.txt` |
| BS(44,43) | (8,-2,5,9) | Trillium, job 2223007 | 30 Aug 2026 | 4.0 h | `results/solutions/champion_firsthit_bs44_43.txt` |
| BS(43,42) | (-7,11,0,0) | Trillium, job 2007533 | 3 Aug 2026 | 0.6 h | `results/solutions/champion_firsthit_bs43_42.txt` |
| BS(42,41) | (0,2,9,9) | Fir, job 51517707 | 29 Jul 2026 | 4.9 h | `results/solutions/champion_firsthit_bs42_41.txt` |

BS(42,41) to BS(44,43) were constructed earlier by Wang and Zhu (arXiv:2506.20296); the examples here are independent
finds by earlier versions of the same program. Their published solutions are in `results/reference/` as controls.
Job-level detail for all six is in [`docs/PROVENANCE.md`](docs/PROVENANCE.md). The other files in `results/solutions/` are
smaller validation solutions (n up to 40) produced by the same program on the way up.

## How the search works

The mathematics of the two-stage search comes from Wang and Zhu and from Đoković and Kotsireas. The work here is in choosing which
candidates to visit, in what order, and when to give up on one.

1. Build the shorter pair, C and D, and keep only pairs that meet the known necessary conditions.
2. Score each pair by how much correlation A and B would still have to cancel. In our measurements, pairs with little left over
   were several tens of times richer in solutions than average, so they go first.
3. Try to complete each pair exactly, with a budget of two million search steps. A pair that runs out is recorded as unresolved,
   not ruled out.
4. Split the work into lanes. Each lane runs as 177 single-core workers on one node for 12 hours and picks up where it stopped.

[`docs/ALGORITHM.md`](docs/ALGORITHM.md) has the detail, and [`docs/PROVENANCE.md`](docs/PROVENANCE.md) has the job, settings and
timing of each record.

## How AI models were used

- **Running the search.** Each day an unattended Claude Code agent read the finished lanes on four clusters, checked any reported
  hit with a separate program, sent out the next lanes and logged what it did for a person to review.
- **Improving the solver.** An OpenAI model proposed exact pruning rules with proof sketches. Each one was tested against small
  cases that can be searched completely before it was used.
- **Trusting the result.** No model decides that a solution is right. A program recomputes it from the definition, and the
  second author also checked the sequences in Maple.

[`docs/WORKFLOW.md`](docs/WORKFLOW.md) describes this as the paper does.

## Build and run the solver

```bash
g++ -O3 -std=c++17 -o wz_match src/solver/wz_match.cpp
WZ_FIRSTHIT=1 WZ_FH_M6=1 ./wz_match 10 5 1 4 0        # a small first-hit search, BS(11,10)
bash tests/run_checks.sh                                # fast self-test, a few seconds
bash tests/run_checks.sh --full                         # adds the regression suite (slow: many small cases, can take a long time)
```

On macOS with a recent Xcode toolchain you may need `export SDKROOT=$(xcrun --show-sdk-path)` first. The cluster runs
used `g++ -O3 -march=native -fopenmp` (GCC 12.3). Reproducing the three records themselves needs hours on a full node;
`manifests/` lists the exact lane for each (class, cell window, stream direction, digest, budget).

## Layout

| Path | Contents |
|---|---|
| `src/solver/` | C++ solvers. `wz_match.cpp` is the program that found all six sequences above; the others are earlier phases and tools (see `docs/ALGORITHM.md`) |
| `src/verifier/` | `verify_bs43.cpp`, a C++ verifier |
| `tools/` | `verify_solution.py`, `verify_npaf.py`, the manifest generator `passh_manifest.py`, the two regression tests (`test_cd_prune.py`, `test_orbit_q.py`) |
| `cluster/` | `cluster_firsthit_probe.sh`, the SLURM job each lane ran (allocation name replaced by `<ALLOCATION>`) |
| `manifests/` | Lane manifests and one `sbatch` line per lane for each cluster (forward and reversed stream) |
| `results/solutions/` | All solution files (sequence data only) |
| `results/reference/` | Published Wang-Zhu solutions for n = 41, 42, 43 |
| `docs/` | `ALGORITHM.md`, `PROVENANCE.md`, `WORKFLOW.md` |
| `tests/` | `run_checks.sh` |

## What was left out

This is a redacted copy of the private repository the searches were run from (exported from its
commit `0f03b41`). The private repository also holds login and allocation names, notification settings, the scripts that
submitted and read cluster jobs, daily logs and working notes, so those are left out. Everything that defines or supports
the results is here: the solver, the verifier, the lane manifests with every submit line, and the solution files.

Differences from the private repository: em dashes and arrows in source comments are plain ASCII (the code is unchanged;
checksums are in `SOURCE_SHA256SUMS`); the allocation name in submit lines and job scripts reads `<ALLOCATION>`; and
solution files carry no internal header comments (their provenance is in `docs/PROVENANCE.md`).

## Citation and licence

See `CITATION.cff`. Code and data are released under the MIT licence (`LICENSE`).

## Acknowledgements

This research was enabled in part by support provided by the BC DRI Group, Calcul Québec (calculquebec.ca), Compute
Ontario (computeontario.ca) and the Digital Research Alliance of Canada (alliancecan.ca).
