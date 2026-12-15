# Workflow and use of AI models

This follows the manuscript (Section 4, *Workflow*) and is repeated here so the repository is self-contained.

The campaign was run by an automated daily procedure. Each day an unattended agent (Anthropic's Claude Code) read the
lanes that had finished on the four clusters, verified any reported hit independently, resubmitted lanes from the manifests,
and appended its actions to an audited log that a human reviewed. Improvements to the solver followed a fixed protocol: a
second model (OpenAI's GPT-6 Astra) proposed exact pruning rules with proof sketches; each proposal was implemented and tested
against exhaustive small cases before it was used (see the manuscript for the full protocol).

A reported solution is accepted only after its autocorrelations are recomputed from the definition by an independent
program. The sequences in the manuscript were also verified in Maple by the second author.

**What is in this repository:** the solver, the verifier, the lane manifests with every submit line, and the solution files.
**What is not:** the automation scripts, their logs and the credentials and settings they ran with.
