# Base Sequence Search

Search code, verification tools, lane manifests and solution files for **base sequences BS(n+1,n)**, the repository
accompanying the manuscript *New base sequences BS(45,44), BS(46,45) and BS(47,46): an update to the base sequence conjecture* (D. Gordon, I. Kotsireas).

The campaign constructed the first known base sequences **BS(45,44), BS(46,45) and BS(47,46)**, and re-found
inequivalent examples of BS(42,41), BS(43,42) and BS(44,43). Every solution in this repository can be verified from the
definition on a laptop in well under a second.

> **About this copy.** This is a redacted copy of the private repository the searches were run from (exported from its
> commit `0f03b41`). The private repository also holds login and allocation names, notification settings, the scripts that
> submitted and read cluster jobs, daily logs and working notes, so those are left out. Everything that defines or supports
> the results is here: the solver, the verifier, the lane manifests with every submit line, and the solution files.
>
> Differences from the private repository: em dashes and arrows in source comments are plain ASCII (the code is unchanged;
> checksums are in `SOURCE_SHA256SUMS`); the allocation name in submit lines and job scripts reads `<ALLOCATION>`; and
> solution files carry no internal header comments (their provenance is in `docs/PROVENANCE.md`).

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

## Verify a solution

Needs Python 3 only.

```bash
python3 tools/verify_solution.py results/solutions/champion_firsthit_bs45_44.txt
python3 tools/verify_solution.py results/solutions/*.txt        # all of them
```

The script recomputes every non-periodic autocorrelation from the definition in two independent ways (its own code and
`tools/verify_npaf.py`) and also checks lengths, ±1 entries and the signature. A solution is accepted only if both agree.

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

## How it works, and how it was run

- [`docs/ALGORITHM.md`](docs/ALGORITHM.md): the two-stage search, signature classes, ordering and budget, lanes.
- [`docs/WORKFLOW.md`](docs/WORKFLOW.md): the automated daily procedure, including the use of AI models, described as in the manuscript.
- [`docs/PROVENANCE.md`](docs/PROVENANCE.md): job, lane, settings and timings of each record.

## Not included

Cluster logins, allocation names, notification and automation configuration, daily logs, working notes, and third-party
papers kept in the working repository. The campaign's runs used the Digital Research Alliance of Canada clusters Fir,
Rorqual, Nibi and Trillium; the submit lines in `manifests/` show how lanes were launched.

## Citation and licence

See `CITATION.cff`. Code and data are released under the MIT licence (`LICENSE`).

## Acknowledgements

This research was enabled in part by support provided by the BC DRI Group, Calcul Québec (calculquebec.ca), Compute
Ontario (computeontario.ca) and the Digital Research Alliance of Canada (alliancecan.ca).
