---
name: analysis-notebook
description: House rules for EDA and analysis notebooks - notebooks that read existing results (simulator sweeps, MLflow runs, Delta tables) and explain them. Read this skill when the user asks to create, extend or tidy an analysis, EDA, sweep or results notebook, including sweep analysis notebooks such as offer_buffer_mw_simulator_sweeps_v2.
---

## What an analysis notebook is

A notebook that reads results that already exist and explains them. It does not produce the results. Running a
simulation, sweep or job is a separate step, done from the chat or a job, never from a notebook cell.

Reference example: `wholesale-bess-trader/poc/loop-offer-buffer-mw/offer_buffer_mw_simulator_sweeps_v2`.

## Rules

### 1. Never run or wait for sims

- No cell launches a simulator run, sweep or job (`w.jobs.run_now`, `bundle run`, `dbutils.notebook.run` of a
  simulator notebook etc).
- No cell polls or sleeps waiting for a run to finish.
- If the results the notebook needs are not there yet, launch the sims from the chat (see the `bess-simulator-run`
  skill), tell the user, and write the notebook against the runs once they exist. Don't add placeholder cells that
  wait for them.
- Every cell must be safe to re-run top to bottom at any time: it only reads.

### 2. Hardcode the sim ids

- Put the ids of the runs the notebook analyses in the first code cell (the settings cell): MLflow parent run ids,
  `simulator_run_name` tags or prefixes, job run ids, `model_run_id`s - whichever identifies the runs.
- Hardcode them as literals, with a short comment saying what each set is (eg batch name, what was varied, date run).
  Don't look them up with "latest run" searches - the notebook must give the same answer next week after newer runs
  land.
- Also put the settings the sims ran with that the analysis needs (eg the swept values, prod value, snapshot dates)
  in that cell, and note which job / config ran them.
- If a lookup by name is unavoidable (eg ids not known when the notebook was written), pin it once the ids are known.
- Include a cell that checks the loaded runs match what the notebook expects (eg only the swept key varies across
  the saved configs, expected number of runs or snapshots, no failed runs silently dropped - report any that are).

### 3. Summary markdown cell at the bottom

- The last cell of the notebook is a markdown cell titled `Summary`.
- Lead with the findings, as bold-led bullets: the answer to the question the notebook asks, with numbers (mean,
  median, interval, win rate, % vs baseline as relevant).
- Then a compact results table if it helps (one row per arm, baseline and best row in bold).
- Then `Caveats` (what could make the result wrong: hindsight, noise, concentration in a few days, dropped runs,
  model simplifications) and `Method` (model, config, runs used, what was varied, metric definitions, how
  comparisons were made).
- Every number in the summary must come from a cell output in the current run of the notebook. Re-check them
  after re-running, and update the summary when the analysis changes.
- Write for someone who hasn't read the code. No references to plans, chat or tickets.

### 4. One or two stakeholder charts

- Add one polished stakeholder chart, two at most, just above the summary cell, each with a short markdown cell
  before it saying what it shows and how to read it. Working / diagnostic charts can go elsewhere in the notebook
  and don't need the same polish.
- Polish means:
  - a plain-English title and suptitle that says the scope (eg number of snapshots, date range)
  - axis labels with units, and what direction is good (eg "lower = offers priced cheaper")
  - the baseline (prod) and the best option marked and labelled with their values
  - uncertainty shown (eg 90% bootstrap interval band) where the chart shows a mean
  - a zero line on change-vs-baseline axes, light grid, legend placed so it covers no data
  - annotations that don't overlap each other, titles or lines - check the rendered output and fix overlaps
  - consistent colours for the same quantity across panels and charts
- Use matplotlib, plotted from dataframes. Put the plotting in a named function (`plot_...`) if it's drawn more than
  once.
- Follow the `chart-create` skill for colours, titles, labels and style.

## Common patterns

Seen across the BESS Trader analysis notebooks (offer buffer sweeps, counterexample sims, gap memo, K/M sweep,
percent of perfect correlates, value concentration, rolling replay vs actual, offer price cap). Follow them by default.

### Title cell

- `# Title` that names the question, then one paragraph: what it answers, that it is read-only ("reads finished
  simulator runs from MLflow - no model solves here"), and the data sources (tables, MLflow experiment).
- Link the notebook it follows on from (eg v1, the main sweep) and say in a sentence what that one found.
- For sim notebooks, a short list of the runs or arms and what each tests.

### Settings cell

- Imports, then every constant the analysis depends on, each with a comment saying why: `experiment_name`, run ids,
  swept values, `prod_*` baseline values, `start_date` (eg "the battery trades fully from June"), the prod job's
  service principal, efficiencies ("prod battery_discharge_efficiency_pct").
- Runs as a dict of name -> id (or name -> (id, regime)), with a comment per entry. A markdown table of runs (run
  name, job run, MLflow parent / child, config path) works well when there are only a few.
- `os.environ["MLFLOW_ENABLE_ARTIFACTS_PROGRESS_BAR"] = "false"` when downloading many artifacts.
- `%pip install ../.. --quiet` + `dbutils.library.restartPython()` in its own cell only when the notebook imports
  project code.

### Loading data

- `spark.sql(..., args={...}).toPandas()` with named parameters, annotated `df: pd.DataFrame = ...`. `CAST` decimals
  to `DOUBLE` in SQL.
- Append-only tables have re-runs: dedupe with `QUALIFY row_number() OVER (...) = 1` and a comment saying which row
  wins and why.
- Small verb-named load / summarise functions with one-line docstrings (`load_parent_summary`,
  `summarise_paired_chains`, `estimate_cap_value`).

### Checks, printed as you go

- After each load, print counts and coverage in one line ("8,376 of 8,687 TPs have an offer", "N days, min to max",
  "X excluded because ...").
- `assert` on the things the analysis assumes: unique index, both arms have the same snapshots, the K=0 run matches
  candidate 0, only the swept key differs across saved configs, shares sum to 100.
- List what was dropped (failed snapshots, missing runs, mismatched pairs) rather than dropping it silently, and
  report it in the caveats.
- Where runs overlap or were rerun, check they reproduce and report the spread.

### Comparisons and statistics

- Pair every arm against the prod baseline on the same snapshot / day, and report the change, not the levels.
- Report per arm: n, mean and median change, % change vs prod (sum of changes / sum of prod), win rate (with a
  small $ tie threshold), and a 90% bootstrap interval on the mean (2,000-5,000 resamples, fixed seed; resample
  whole days when snapshots in a day are correlated).
- Check concentration: share of the total gain from the top 1-2 snapshots or days. Price spikes dominate means.
- State the unit and window on every $ number ("$ per 20 h window", "$ per day") and use the SOC-adjusted profit
  metric so runs that drain the battery aren't rewarded.
- Print the headline result as a one-line f-string under the cell that computes it (best arm, mean, median, interval,
  win rate).

### Markdown between sections

- Numbered `##` sections, each with a short markdown cell before the code: what it computes, how to read the table
  or chart, and what's not modelled.
- A definitions cell when there are many features or metrics (name: meaning, units, whether it is a lever).
- Look for false positives explicitly when a result looks too good (eg a monotonic gain that never turns over):
  list the ways the method could reward it and check each.

### Outputs for memos

- When charts feed a memo, save them to `/Volumes/dev_analytics/wholesale_bess_trader/dev_bess_trader_vol/memo_img/<memo>/`
  (not the repo) and add a check that every image the memo links to exists.

### Things seen that the rules above replace

- Looking runs up with "latest parent per run name" (`search_runs` + `drop_duplicates`) - pin the ids instead.
- Findings cells in the middle of the notebook, or no summary at all - the summary goes last.
- References to plans or PRs in markdown or comments ("PR1 of docs/plans/...") - not allowed.
- Cells that load interim results (`summary_latest.csv`) and show progress of running sims - the notebook is written
  once the sims have finished.

## Building the notebook

- Load the `notebook-authoring` skill first.
- Structure: title + context markdown, settings cell (rule 2), load cell, checks cell, analysis sections (markdown
  heading + code), stakeholder chart(s), summary.
- Run the cells in the notebook so the outputs are saved, then write the summary from those outputs.
- Before finishing, check against the four rules: no cell runs or waits for sims, ids are literals, the last cell
  is the summary, and there are at most two stakeholder charts that render cleanly.
