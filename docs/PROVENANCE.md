# Provenance

Job-level record of how each sequence in the manuscript was found. Settings are the environment variables read by
`src/solver/wz_match.cpp` through `cluster/cluster_firsthit_probe.sh`; the submit line of each lane is in `manifests/`.
Every sequence was verified independently after it was found (see `tools/verify_solution.py`).

## The three new records

| | BS(45,44) | BS(46,45) | BS(47,46) |
|---|---|---|---|
| n | 44 | 45 | 46 |
| Signature class | (-9,-9,0,4) | (-2,12,3,5) | (-1,-5,4,12) |
| Cluster, job | Rorqual 22037999 | Fir 62598543 | Fir 64146902 |
| Lane | H44G2700 | H45gr1500 | H46ar4500 |
| Stream | forward (`WZ_FH_STREAM_REV=0`) | reversed (`=1`) | reversed (`=1`) |
| Cells | [2700, 3000) | [1500, 1800) | [4500, 4800) |
| Class-list digest (`WZ_FH_EXPECT_DIGEST`) | 97de47dafb56bead:10182d24bbf95783 | caa5240111290ee0:302183b400477fa7 | 547e98f1d55d1863:21ae3aecdaae05b3 |
| Job start | 1 Oct 2026 09:45 EDT | 3 Oct 2026 06:43 PDT | 14 Oct 2026 02:50 PDT |
| Time to hit | 14,731 s (4.1 h) | 39,229 s (10.9 h) | 29,963 s (8.3 h) |
| Completion nodes of the winning candidate | 159,806 | 1,516,067 | 226,544 |
| Flatness score | 120 | 144 | 142 |
| Run of the lane | 1 | 1 | 2 |

Common to all three: `WZ_FH_PROF_ORDER=3` (deterministic orbit-minimum cell order), `WZ_FH_ORBIT_CANON=1`,
`WZ_FH_ORBIT_Q=1`, `WZ_FH_ORBIT_QPRUNE=1`, `WZ_FH_DRAIN_TOP=50000`, `WZ_FH_AB_BUDGET=2000000`, `FH_NARMS=177`. The n = 45 and
n = 46 lanes also set `WZ_FH_ENDPOS=1`. The BS(45,44) run used a build with the outer-lag tables off (it started before they
were deployed); the later two used builds with them on.

The completion budget is 2×10^6 nodes: BS(46,45) needed three quarters of it, the other two about a tenth.

## Earlier examples (BS(42,41) to BS(44,43))

Found in July and August 2026 by earlier versions of the same program, before the orbit canonicalization and the outer-lag
tables were added. Wang and Zhu constructed these orders first; these are independent finds.

| | BS(42,41) | BS(43,42) | BS(44,43) |
|---|---|---|---|
| Class | (0,2,9,9) | (7,11,0,0) | (8,-2,5,9) |
| Cluster, job | Fir 51517707 | Trillium 2007533 | Trillium 2223007 (lane T43b327) |
| Job start | 29 Jul 2026 21:07 PDT | 3 Aug 2026 19:46 EDT | 30 Aug 2026 03:22 EDT |
| Time to hit | 17,709 s (4.9 h) | 2,281 s (0.6 h) | 14,441 s (4.0 h) |
| Completion nodes | 212,872 | 86,976 | 88,616 |
| Flatness score | 124 | 150 | 130 |
| Search settings | `WZ_FH_PROF_ORDER=1`, `WZ_FH_PROF_SKIP=8`, `FH_NARMS=178`, `WZ_FH_AB_BUDGET=50000000` | reversed stream, checkpointed lane | window 327, `WZ_FH_ORBIT_CANON=1`, `FH_NARMS=178` |

BS(43,42) was found independently by three lanes on two clusters, all converging on the same quadruple (up to swapping C and D).

## Errata

An earlier claimed BS(28,27) from a previous version of the program was retracted: its file failed an independent check at
nine non-zero shifts. It is not included in this repository.
