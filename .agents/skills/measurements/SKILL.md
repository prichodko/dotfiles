---
name: measurements
description: Design, run, or assess performance benchmarks and model evaluations when a measured result informs a decision. Use for speedup or regression claims, latency or throughput comparisons, and evaluation scores; not routine test execution or unmeasured code review.
---

# Measurements

## Design the comparison

State the decision, primary metric and unit, representative workload or population, and smallest effect that would matter before running a comparison. For existing results, assess whether the original setup supports the claimed decision.

Choose a meaningful baseline and record the versions, configuration, data, hardware, concurrency, and cache conditions that affect comparability. Compare equivalent work. Use the existing harness when it fits; add a script only when it improves reproducibility or reliability.

Set a practical run budget and stopping condition. Scale repetition to variability and the decision; do not impose a fixed trial count or keep running until a preferred result appears.

## Verify what was measured

Confirm that each variant actually completes the intended task. Account for errors, timeouts, skipped cases, retries, and cached work; keep completion rates and score denominators visible. Retain raw observations or pointers to them.

Use repeated trials for variable results. Pair comparable cases or alternate variants where useful to reduce ordering and environment effects. Distinguish repeated observations of the same cases from broader coverage of the population. Report spread or an appropriate uncertainty estimate rather than a single favorable run. If the evidence cannot distinguish a meaningful effect from noise within the budget, report an inconclusive result.

For performance, inspect a profile or counters when explaining the limiting factor. Check whether setup, I/O, caching, concurrency, or omitted work explains the apparent change. Separate a measured bottleneck from a hypothesis; timing alone does not establish the cause.

For model evaluations, compare the same cases under a consistent rubric and record model, prompt, grader, and sampling settings. Inspect errors and the distribution of wins and losses, not just the aggregate. Check for grader failures, leakage, and changes to the evaluated task. Use held-out cases when tuning could otherwise overfit the evaluation.

## Report the evidence

Keep the baseline and candidate values, units, absolute and relative differences where meaningful, sample or run counts, completion rates, and variability with the claim. Include the configuration and command or artifact needed to reproduce it.

State what the evidence supports, what remains uncertain, and whether it changes the original decision. Label causal explanations as measured or inferred. Keep conclusions within the workload and conditions tested; do not generalize a microbenchmark or a narrow evaluation to the whole product without evidence.
