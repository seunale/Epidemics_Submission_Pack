 HCV transmission model: reproducibility information

1. Model versions and software

NetLogo 6.4.0 is required. The model investigates the consequences of alternative network mixing and syringe-sharing assumptions among people who inject drugs (PWID).

- Original submission: `Final_Optimised_M1.tmp.nlogo` (original archive filename).
- Revised experiments: `HCV_ABM_Final.nlogo`, a consolidated rerun with the full comparison experiment configuration,correlated sharing experiment, and exposure-rank reporters incorporated from the earlier experiment models. 

The consolidated file is intended to reproduce the revised experimental configurations. 

2. Parameter selection and historical calibration

The original submission used BehaviorSearch to investigate syringe-sharing and epidemiological parameters. The original calibration-related files identified in the archive documentation are:

- `syringe-sharing prevalence calibration.py` (retained in the revised version)
- `calibration of epidemiological parameters.py`
- `lambda_s_sharing_rate_search.xlsx` (retained also)
- `calibrate preva.finalCheckedBests.csv`

The revised manuscript uses literature-informed parameter selection rather than formal statistical calibration. Six transmission probabilities were examined with reference to published Irish primary-incidence estimates, and beta = 0.10 was selected for the main comparison. The six-value grid is also used to examine sensitivity to transmission probability. Common parameter values are retained across formulations except where explicitly varied in the experimental design. The alternative values are exploratory settings, not independently estimated Irish transmission probabilities.

3. BehaviorSpace experiments

All experiments below are embedded in `HCV_ABM_Final.nlogo`. Each runs for eight simulation years (2,912 daily ticks; 364 days per year), with 100 replicate identifiers per parameter combination, except the run-stability experiment, which uses 1,000.

##| Experiment name | Models | Homophily | Beta | Annual treatment probabilities, years 1-2 / 3-8 | Runs |
|---|---|---|---|---|---:|
| 01 FULL comparison six beta M1-M5 all homophily 100 seeds | M1-M5 | all four | 0.0044, 0.01, 0.02, 0.05, 0.10, 0.20 | 0.05 / 0.10 | 12,000 |
| TREATMENT SENSITIVITY low main high M1 M2 M3 M4 M5 | M1-M5 | all four | 0.10 | low: 0.025 / 0.05; main: 0.05 / 0.10; high: 0.10 / 0.15 | 6,000 |
| CORRELATED SHARING EXPERIMENT | M4, M5 | all four | 0.10 | 0.05 / 0.10 | 1,600 |
| 05 Top 20 percent exposure rank | M3, M4, M5 | none, high | 0.10 | 0.05 / 0.10 | 600 |
| RUN STABILITY M1 main beta 0.10 1000 seeds | M1 | none | 0.10 | 0.05 / 0.10 | 1,000 |

The run-stability experiment uses the configuration RUN STABILITY M1 main beta 0.10 1000 seeds . Sort by replicate-id and use the first 5, 10, 50, 100, 200, 300 and 1,000 runs to assess Monte Carlo precision for final-year infection counts (`item 7 annual-prevalence-count-list`) and primary incidence (`item 7 annual-primary-incidence-rate-list`).

The full comparison produces a single dataset for both the main comparison (beta = 0.10 subset) and the six-value primary-incidence sensitivity analysis. M1 has no explicit degree-based homophily; its four homophily labels are retained for consistency with the factorial grid.

The treatment experiment retains uses TREATMENT SENSITIVITY low main high M1 M2 M3 M4 M5,  All three treatment schedules are exported in one dataset. The correlated-sharing experiment crosses uniform and sharing-propensity-weighted lender selection (`correlated-sharing?` false and true). All other experiments use uniform lender selection.

The exposure-rank experiment ranks agents by cumulative infectious-source receptions, selects the highest-ranked 20% (ceiling of 0.20 times population size; 201 agents for 1,001 agents), and breaks ties by agent identifier. It records core representation, enrichment relative to the actual core population fraction, reception fractions by group and recipient infection status at the time of reception, and agent-level rows. The joint infected-core reception fraction uses all receptions among the selected agents as its denominator; the conditional infected-core fraction uses only receptions to selected core agents.

4. Common settings

##| NetLogo variable | Value |
|---|---|
| pop-size | 1001 |
| initial-infected | 600 |
| lambda-x | 2 |
| lambda-s | 1.46 |
| p-share | 0.012 |
| degree_scenario | baseline |
| duration-lambda | 3 |
| duration-min-years | 2 |
| duration-max-years | 6 |
| initial-stagger? | true |
| debug-mode? | false |

The Poisson parameters refer to the distributions before capping. Initial partnership remaining durations are staggered. The interface switch `initial-stagger?` defaults to on; `correlated-sharing?` defaults to off. BehaviorSpace explicitly sets both switches for every experiment. The full comparison records realised mean injections, sterile syringe availability and assigned partnership duration.

5. Random seeds and replication

The original submission and historical BehaviorSearch searches did not use a prescribed fixed-seed protocol. Exact original stochastic trajectories cannot therefore be reconstructed from the settings alone.

For the revised experiments, setup assigns `run-seed = 1000000 + replicate-id` before stochastic population and network initialisation. Replicate identifiers 1-100 correspond to seeds 1000001-1000100. The run-stability experiment uses identifiers 1-1000 and seeds 1000001-1001000. BehaviorSpace repetitions are set to 1 because the replicate identifier supplies the replication dimension.

Corresponding runs across experimental configurations use the same initial seed. This provides a matched-seed design for paired comparisons. Structural and behavioural differences can change the order and number of random draws, so identical initial seeds do not imply identical stochastic events or guarantee variance reduction. Different replicate identifiers receive different seeds.

6. Running the experiments

1. Open `HCV_ABM_Final.nlogo` in NetLogo 6.4.0.
2. Select Tools > BehaviorSpace and choose an experiment from Section 3.
3. Check the parameter settings, replicate identifiers 1-100 (1-1000 for run stability), repetitions = 1, setup command `setup` (or `setup-treatment-sensitivity` for the treatment and run-stability experiments), go command `go`, and time limit 2912 steps. Metrics are recorded at the end of each run.
4. For an initial test, duplicate the experiment and restrict replicate-id to 1 or 10 and the other parameters to a single combination. Check that the run completes and annual output lists contain eight entries. Restore the full grid for production runs.
5. Run the experiment and select Table output (CSV). Save each experiment to a separate file. Retain the original CSV headers and metadata.
6. Check the number of rows, parameter combinations, replicate identifiers and seeds against the experiment design before analysis. Output row order may differ when running in parallel.

Annual wide-format metrics use `item 0` through `item 7` for simulation years 1-8. The correlated-sharing experiment retains its original list-format annual metrics. Primary incidence is first infections per 100 never-infected susceptible person-years; all-infection incidence includes reinfections and uses all susceptible person-time. Monte Carlo confidence intervals describe finite-replication uncertainty conditional on the model assumptions.

7. Analysis software and data organisation

The analysis scripts use Python 3 with pandas, numpy, scipy, matplotlib and openpyxl. Install the dependencies with:

```bash
python -m pip install pandas numpy scipy matplotlib openpyxl
```

Retain raw BehaviorSpace tables, reformatted analysis inputs, Python scripts and derived figures/tables in the `full analysis` directory. Keep historical calibration materials separate from the revised fixed-seed results. The filenames below describe the intended repository layout; local paths in scripts must be adjusted to the actual locations of the files.

7.1 Main comparison and selection of main transmission probability 0.10

The full comparison experiment generates 12,000 records in one table. Retain all six beta values. The main comparison uses beta = 0.10; the transmission sensitivity analysis uses the complete grid. No separate transmission-sensitivity simulation is necessary.

- "HCV_full_comparison.xlsx","Full comparison beta sweeps", "TREATMENT_SENSITIVITY","CORRELATED_SHARING_EXPERIMENT","main top_rank_20%_core_exposure","HCV_top20_reformatted", "HCV_top20_agent_records", "run_stability_reformatted" .
- `All the python analysis are consolidated into a single file named: "Reproduce the Model Analysis with Python and the output datasets".

-Each of the analysis can be reproduced by using the dataset corresponding to the analysis in the python scripts.
