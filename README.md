# Stabilizing periodic orbits from return data

**Can a more accurate one-step predictor give a worse feedback controller?** On a Rössler orbit, a quadratic model reduced prediction error, yet its full lifted feedback failed on all 120 follow-up starts. Designing feedback on the physical section with the **same predictor** succeeded on all 120. A simple linear baseline matched that result.

[One-page research note](docs/research_brief.pdf) · [Method and all eight comparisons](docs/method.md) · [Trial data](results/trials.csv) · [Analytical bound](verification/README.md) · [中文导读](docs/overview_zh.md)

<p align="center">
  <img src="docs/figures/unstable_hopf_original.png" width="48%" alt="Open-loop trajectories diverge on either side of a black circular target orbit">
  <img src="docs/figures/rossler_upo_original.png" width="48%" alt="Selected unstable periodic orbit and a red section point inside the Rössler attractor">
</p>

*Two targets in the original MATLAB open-loop plots. The black curve marks the periodic orbit. The red dot on the Rössler orbit marks the selected section crossing.*

## From an orbit to a feedback problem

For an autonomous oscillator, the goal is to recover a path while allowing the phase to shift. Measure the displacement $\xi$ from a particular crossing, choose a scalar input $v$, and hold it until the next return. Now the target is a fixed point of a low-dimensional map. For periodically forced systems the sampling clock is one forcing period.

The experiments fit $z^+\approx Az+B_0v+\widetilde Bzv$ using section data. The key comparison changes **where the gain is designed**. One design treats all lifted coordinates as independent. The other uses the first-order section dynamics and can correct the input using the learned nonlinear terms. Every test integrates the nonlinear ODE with the chosen feedback.

On Rössler, the full design's mean spectral radius was **0.183**. Recomputing features after each measured crossing changes the fitted state derivative. Its spectral radius was **1.531**, close to **1.544** from finite differences of the nonlinear simulation. The fitted section already warned of local expansion.

## Try the Hopf example

Use MATLAB from the repository root. These commands train from scratch and need no archived MAT files. Tested with R2023b. For chaotic orbit search, the code tries `fsolve` when available and includes a Newton fallback.

```matlab
run_tests
returns = run_demo();
```

<p align="center">
  <img src="docs/figures/phase.png" width="48%" alt="Five feedback trajectories approach the target unit circle">
  <img src="docs/figures/convergence.png" width="48%" alt="On a logarithmic scale the open-loop error grows while closed-loop error approaches 10 to the power minus six">
</p>

*Five initial offsets under feedback, then one matched start at $\xi_0=0.15$. After eight returns the absolute section error is 0.993 open loop and about $1.1\times10^{-6}$ closed loop, near the numerical integration floor. The illustration continues the uncontrolled trajectory beyond the local escape threshold.* [Return values](results/demo.csv)

## Compare controllers

```matlab
[summary, trials] = run_comparison();
```

This longer run writes `output/comparison/summary.csv` and `trials.csv`. Five systems, six data splits, 40 initial states per split and eight policies give **1,200 matched starts and 9,600 nonlinear rollouts**. The first three splits informed the design. The table uses only the three follow-up splits. Each entry counts successes out of 120. A success requires 12 valid returns without escape and a final error below both the system tolerance and 10% of the initial error.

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
# After running run_comparison in MATLAB
python verification/check_results.py output/comparison
```

## What is established

- **Simulation.** A low validation error and a stable fitted spectrum can coexist with unstable feedback. The [finite-difference check](src/analysis/returnJacobian.m) uses the simulated plant for diagnosis. It is excluded from gain selection.
- **Analysis.** For [eleven specified radial systems and frozen linear gains](verification/README.md), the known equations give $|\xi^+|\leq 0.45|\xi|$ on the listed intervals under ideal section feedback. This proof does not cover the demo policy, retrained gains or chaotic systems.
- **Scope of SafEDMD.** The structured regression draws on [Strässer et al., SafEDMD](https://doi.org/10.1016/j.automatica.2025.112732) and the [authors' implementation](https://github.com/rstraesser/SafEDMD). Here return time may depend on state and input. The original fixed-time error analysis and robust synthesis are not assumed to transfer. [Kruse, Just and Starke](https://doi.org/10.1137/24M171303X) study direct trajectory-based gain design for periodic orbits.

## Project layout

- [src](src/) contains the model, control, simulation and plotting functions. [tests](tests/) contains the MATLAB test cases discovered by `run_tests`.
- [experiments](experiments/) groups the single-system [quick runs](experiments/quick/), [system families](experiments/rich/) and [supplemental studies](experiments/supplemental/).
- [results](results/) holds the comparison tables for this revision. [verification](verification/) contains the Python checks, frozen coefficients and proof. Fresh runs write to the ignored `output/` directory.
- [docs](docs/) contains the methods and original MATLAB figures. [Original manuscript](docs/manuscript/) and [historical notes](docs/archive/) are kept separately. See the [中文目录说明](docs/file_structure_zh.md).

## Other experiments and the original manuscript

The following MATLAB entry scripts can clear the workspace. Start them in a fresh session.

| Entry | Purpose |
|---|---|
| [run_quick.m](run_quick.m) | Three-system screening run with dictionary and gain selection. [Results](docs/quick_results_summary.md) |
| [run_full.m](run_full.m) | Larger sample budgets for the three default systems |
| [run_rich.m](run_rich.m) | The full catalogue of 28 systems in [makeSystem.m](src/systems/makeSystem.m) |
| [Supplemental experiments](experiments/supplemental/run_supplement_all.m) | Run after the rich suite for dictionary, saturation, basin, training-size and noise studies |
| [Original Chinese manuscript](docs/manuscript/dynamic.pdf) | Chapters 3 and 4, retained for context. The matched comparison and subsequent corrections are documented separately. |

These screening runs use simulation to select gains and write under `output/v2/`. The [original 28-system tables](docs/archive/rich_results_summary.md) describe an earlier protocol. The old forced Van der Pol reference failed a fixed-point check. Current code verifies every target before sampling. Positive sampled margins are diagnostics only.

[Apache License 2.0](LICENSE)
