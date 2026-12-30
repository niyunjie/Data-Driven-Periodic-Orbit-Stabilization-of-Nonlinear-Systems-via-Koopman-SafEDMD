# Stabilizing periodic orbits from return data

**Can a more accurate one-step predictor give a worse feedback controller?** On a Rössler orbit, a quadratic model reduced prediction error, yet its full lifted feedback failed on all 120 follow-up starts. Designing feedback on the physical section with the **same predictor** succeeded on all 120. A simple linear baseline matched that result.

[All 28 cases](results/followup.csv) · [One-page Rössler case study](docs/research_brief.pdf) · [Method and all eight comparisons](docs/method.md) · [Trial data](results/trials.csv) · [Analytical bound](verification/README.md) · [中文导读](docs/overview_zh.md)

<p align="center">
  <img src="docs/figures/unstable_hopf_original.png" width="48%" alt="Open-loop trajectories diverge on either side of a black circular target orbit">
  <img src="docs/figures/rossler_upo_original.png" width="48%" alt="Selected unstable periodic orbit and a red section point inside the Rössler attractor">
</p>

*Two targets in the original MATLAB open-loop plots. The black curve marks the periodic orbit. The red dot on the Rössler orbit marks the selected section crossing.*

## From an orbit to a feedback problem

For an autonomous oscillator, the goal is to recover a path while allowing the phase to shift. Measure the displacement $\xi$ from a particular crossing, choose a scalar input $v$, and hold it until the next return. Now the target is a fixed point of a low-dimensional map. For periodically forced systems the sampling clock is one forcing period.

The experiments fit $z^+\approx Az+B_0v+\widetilde Bzv$ using section data. The key comparison changes **where the gain is designed**. One design treats all lifted coordinates as independent. The other uses the first-order section dynamics and can correct the input using the learned nonlinear terms. Every test integrates the nonlinear ODE with the chosen feedback.

On Rössler, the full design's mean spectral radius was **0.183**. Recomputing features after each measured crossing changes the fitted state derivative. Its spectral radius was **1.531**, close to **1.544** from finite differences of the nonlinear simulation. The fitted section already warned of local expansion.

## Run the complete study

Open this directory in MATLAB and enter one command.

```matlab
run
```

[run.m](run.m) runs the tests, the Hopf example, the 28-case comparison, dictionary and gain screening, two additional data budgets and the supplemental experiments. No archived models are required. The example appears first in `output/demo/`. The full study includes 672 supplemental refits and can take hours. Check `output/status.txt` for the current stage. After an interruption, enter `run` again to reuse completed numerical jobs.

Tested with MATLAB R2023b. Parallel Computing Toolbox enables a local thread pool. The serial path uses the same seeds. Periodic point search has a Newton fallback when `fsolve` is unavailable. The project command takes precedence over MATLAB’s `run` inside this folder. Ordinary calls with an M-file name still execute that script in the caller’s workspace.

### Hopf example

<p align="center">
  <img src="docs/figures/phase.png" width="48%" alt="Five feedback trajectories approach the target unit circle">
  <img src="docs/figures/convergence.png" width="48%" alt="On a logarithmic scale the open-loop error grows while closed-loop error approaches 10 to the power minus six">
</p>

*Five initial offsets under feedback, then one matched start at $\xi_0=0.15$. After eight returns the absolute section error is 0.993 open loop and about $1.1\times10^{-6}$ closed loop, near the numerical integration floor. The illustration continues the uncontrolled trajectory beyond the local escape threshold.* [Return values](results/demo.csv)

## Compare controllers across 28 cases

The [catalog](results/catalog.csv) lists 11 unstable radial or elliptical cycles, five classical oscillators, five forced responses and seven periodic orbits in chaotic systems. The 28 cases include parameter variants. Six data splits per case, 40 matched starts per split and eight policies give **6,720 matched starts and 53,760 nonlinear rollouts**.

The last three splits provide 120 follow-up starts per case. Success requires 12 returns without escape and a final error below both the absolute tolerance and 10% of the initial error. In nine cases open loop already met this criterion on all 120 starts. In 16 other cases joint linear and corrected tangent feedback both reached 120/120 from an open-loop count of zero. Halvorsen had partial success. On Lorenz and forced Van der Pol every policy scored zero.

![Four policies compared on all 28 cases using follow-up starts](docs/figures/followup.png)

The [full table](results/followup.csv) gives all eight policies. The five cases from the pilot study are shown below for continuity.

| System | Open loop | Joint linear | Full quadratic lift | Tangent gain | Tangent + input correction |
|---|---:|---:|---:|---:|---:|
| Unstable Hopf | 0 | 120 | 0 | 120 | 120 |
| Skewed ellipse with shear | 0 | 120 | 0 | 120 | 120 |
| Rössler | 0 | 120 | 0 | 120 | 120 |
| Halvorsen | 0 | 67 | 0 | 59 | 69 |
| Forced Van der Pol | 0 | 0 | 0 | 0 | 0 |

On Halvorsen the correction also increased escapes from 19 to 21. The best count was 70 with a bilinear model in state coordinates and the same correction. The [complete comparison](docs/method.md) includes unsuccessful cases, shared-data baselines and the local derivative check. Three follow-up fits per system give limited evidence for generalization.

**Check the saved results without MATLAB.** Both scripts use the Python 3.10+ standard library. The first reconstructs counts and checks pairing from the [summary](results/comparison.csv) and [trial records](results/trials.csv). The second recomputes inequalities for eleven archived controllers.

```sh
python verification/check_results.py
python verification/verify_radial.py
# Check a new MATLAB run
python verification/check_results.py output/comparison
```

## What is established

- **Simulation.** A low validation error and a stable fitted spectrum can coexist with unstable feedback. The [finite-difference check](src/analysis/returnJacobian.m) uses the simulated plant for diagnosis. It is excluded from gain selection.
- **Analysis.** For [eleven specified radial systems and frozen linear gains](verification/README.md), the known equations give $|\xi^+|\leq 0.45|\xi|$ on the listed intervals under ideal section feedback. This proof does not cover the demo policy, retrained gains or chaotic systems.
- **Scope of SafEDMD.** The structured regression draws on [Strässer et al., SafEDMD](https://doi.org/10.1016/j.automatica.2025.112732) and the [authors' implementation](https://github.com/rstraesser/SafEDMD). Here return time may depend on state and input. The original fixed-time error analysis and robust synthesis are not assumed to transfer. [Kruse, Just and Starke](https://doi.org/10.1137/24M171303X) study direct trajectory-based gain design for periodic orbits.

## Where to look

| Contents | Saved evidence | Generated by `run` |
|---|---|---|
| Target checks and matched comparisons | [Targets](results/catalog.csv) · [Follow-up counts](results/followup.csv) · [All splits](results/comparison.csv) | `output/comparison/` |
| Hopf example | [Crossings](results/demo.csv) | `output/demo/` |
| Dictionary, gain and radius sweeps | [28 cases](results/rich.csv) · [140 radius settings](results/radius.csv) · [Small budget](results/quick.csv) · [Large budget](results/full.csv) | `output/v2/rich/`, `quick/` and `full/` |
| Dictionary ablation, basins, saturation, sample size and noise | [168 dictionary candidates](results/dictionaries.csv) · [Experiment plan](src/pipeline/supplementPlan.m) | `output/v2/supplemental/` |

The screening stages select gains with extra nonlinear simulations and count absolute-threshold successes. In the 28-case run, the selection procedure chose the linear dictionary 27 times and cubic monomials once, on the weak Van der Pol oscillator. The sampled diagnostic was positive in 24 cases. See the [three-case example](docs/quick_results_summary.md) and [project guide in Chinese](docs/file_structure_zh.md) for the distinction from the paired comparison. The [numerical code](src/) and [tests](tests/) are separate from the [saved tables](results/). New runs leave these tables untouched.

The [Chinese manuscript](docs/manuscript/dynamic.pdf) and [historical 28-case tables](docs/archive/rich_results_summary.md) document an earlier protocol. The historical forced Van der Pol reference failed its fixed-point check. The current study verifies every target before sampling. Positive sampled margins provide diagnostic evidence only.

[Apache License 2.0](LICENSE)
