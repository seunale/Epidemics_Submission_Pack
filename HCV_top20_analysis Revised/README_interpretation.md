# HCV top-20% exposure mechanism: analysis notes

Input contains 600 run-level records.
M1 is excluded: it has no homophily and no comparable outer/inner/core grouping.
M3: degree heterogeneity + homophily, uniform sharing probability.
M4: M3 plus group-level syringe-sharing probability heterogeneity.
M5: individual-level sharing probability heterogeneity.

## Primary hypothesis
Does high homophily increase the fraction of top-exposed agents' infectious-source receptions
that occur in core agents while they are already infected?
Primary reporter: Top 20% receptions to infected core joint fraction

## Comparisons
High minus none is calculated *within each model* using matched replicate IDs.
A paired t confidence interval/test is reported for the mean within-replicate difference.
Matched seeds make a paired comparison convenient but do not guarantee identical
random-number consumption or a strict common-random-numbers experimental design.
Exploratory p values are not proof of a causal biological mechanism.
Holm adjustment is applied to the three primary model-specific tests only.
Other metrics and p values are descriptive/exploratory; avoid uncorrected multiple-testing claims.

## Interpretation cautions
Core enrichment = (core fraction among top-exposed agents) / (core population fraction).
Joint infected-core fraction is weighted by receptions, not by number of agents.
Infected at end is distinct from infected at time of reception.
Nonsusceptible is not necessarily the same as actively infected.
All reception measures are cumulative across the run, not annual rates.
These are receptions from infectious sources, not transmission events.
The top 20% are selected by cumulative receptions within each run.
Results at beta=0.10 do not establish robustness across the six-beta grid.
Homophily contrasts are within-model; across-model differences also reflect sharing heterogeneity.
The top-20% joint fraction alone cannot establish the proportion of all population receptions
going to infected core agents; the denominator is only receptions to top-exposed agents.
High core concentration may reflect degree and sharing opportunities; this diagnostic is
mechanistic supporting evidence, not definitive causal mediation.

## Outputs
00_data_quality_checks.csv: completeness and enrichment consistency.
01_group_summaries.csv: per-setting run-level means and 95% confidence intervals.
02_within_model_contrasts.csv: paired high-minus-none comparisons.
01_mechanism_summary.png / .pdf: six panel summary.
02_high_minus_none.png / .pdf: effect-size plots.
agent_level_top20_expanded.csv: parsed agent records.
03_agent_reporter_reconciliation.csv: check reported metrics against agent records.
04_top20_group_composition.csv: outer/inner/core makeup of top-exposed agents.

## Primary comparisons (high minus none)

M3: +0.00238 (95% CI -0.00268 to +0.00745)
M4: +0.03079 (95% CI +0.02230 to +0.03927)
M5: +0.03769 (95% CI +0.02999 to +0.04539)

See 02_within_model_contrasts.csv for numerical results.
