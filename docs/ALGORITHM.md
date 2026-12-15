# Algorithm

A summary of the method as described in the manuscript (Section 4, *Algorithms*). The mathematics of both stages is due to
Wang and Zhu and to Đoković and Kotsireas; the contribution here is how much of the candidate space is visited, in what
order, and how early a hopeless completion is abandoned.

## Two stages

1. Enumerate candidate pairs **(C;D)** of length n that satisfy the necessary conditions.
2. Try to complete each candidate with a pair **(A;B)** of length n+1 by exact backtracking.

The hash-join form of the matching step is described at the top of `src/solver/wz_match.cpp`.

## Signature classes and the (C;D) stream

A quadruple in BS(n+1,n) has row sums (a,b,c,d) with a²+b²+c²+d² = 2(2n+1), so the search splits into finitely many
signature classes. Within a class, (C;D) is built from the outside in by placing mirror quads
(c_i, d_i, c_{n+1-i}, d_{n+1-i}), and the partial sums of C and D over residue classes modulo 6 are tracked against a
fixed target profile, so each class is cut into profile cells that are searched independently.

## Ordering and budget

For each (C;D) the **flatness score** is the sum over s ≥ 1 of |N_C(s) + N_D(s)|, the total correlation that (A;B) would
have to cancel. In the authors' measurements, flat candidates were several tens of times richer in solutions than the
stream average. Cells are therefore processed flattest-profile first, and within a cell the candidates are buffered and
completed in ascending score. Each completion has a budget of 2×10^6 search nodes; a candidate that exhausts it is recorded
as *unresolved*, not as excluded.

## Exact (A;B) completion

The completion places mirror quads (a_i, b_i, a_{n+2-i}, b_{n+2-i}) from both ends inward and maintains the residual
correlation at every shift. Besides the usual bounds, two exact prunes cut the tree (see the manuscript for the proofs and
the comparison runs: identical (A;B) and never more nodes, from n = 41 to 46, and exhaustive comparison at small n).

## Search policy and lanes

Within a class each profile cell streams far more candidates than can be completed, so the search is deliberately not
exhaustive within a cell. A **lane** owns a window of 300 consecutive cells in the deterministic order and, in each cell,
completes the 50,000 flattest of the first 500,000 streamed candidates. The forward and the reversed stream of a cell are
separate lanes, so every window is searched from both ends. A lane runs as 177 single-core arms on one node for 12 hours,
checkpoints every arm, and resumes where it stopped when resubmitted. The cell order does not depend on the toolchain and each
lane carries a digest of its class list that the job checks before it starts, so two machines never disagree about which
cells a lane covers.

## Where it is in the code

| Source | Role |
|---|---|
| `src/solver/wz_match.cpp` | The first-hit search used for the six sequences in the README (environment variables `WZ_FH_*`, `FH_NARMS`) |
| `src/solver/wz_generate.cpp` | Generate-then-backtrack solver (Wang-Zhu style) |
| `src/solver/wz_exact.cpp`, `wz_exact_t23.cpp`, `t23_filter.cpp`, `enum_m3_tuples.cpp` | Exact backtracking with theorem pruning and its helpers |
| `src/solver/wz_sa_v8.cpp` | Earlier simulated-annealing approach |
| `src/solver/gpu/` | GPU experiment; not used for any result |
