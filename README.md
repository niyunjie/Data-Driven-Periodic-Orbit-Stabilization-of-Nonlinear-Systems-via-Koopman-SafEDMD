# Data-Driven Stabilization of Periodic Orbits

**Koopman learning on Poincaré sections** · [28 cases](results/followup.csv)

How can we stabilize an oscillation while letting the system move freely along its orbit? This MATLAB project uses a **Poincaré return map** to turn the orbit into a fixed point. It learns the map from simulated crossings using a model inspired by **SafEDMD**, then tests the feedback on the nonlinear differential equations.

**Can a more accurate predictor give worse feedback?** On a Rössler orbit, a quadratic model reduced one-step prediction error, yet feedback designed in the full lifted space succeeded on **0 of 120** follow-up starts. Designing the gain on the physical section with the same predictor succeeded on **120 of 120**. A simple linear baseline also reached **120 of 120**.

<p align="center">
  <img src="docs/figures/rossler_upo_original.png" width="49%" alt="A black periodic orbit inside the Rössler attractor. A red dot marks the target crossing.">
  <img src="docs/figures/rossler_feedback.png" width="49%" alt="Median error over twelve returns. Full lifted feedback stays far from zero while the tangent and linear designs converge toward the numerical floor.">
</p>

*The red point on the left marks the target crossing. The curves on the right show median section error over the same 40 starts for the first follow-up fit (seed 701).* [Curve data](docs/figures/rossler_returns.csv)

[Run the study](#run-the-study) · [Check the saved results](#check-the-saved-results) · [Original version](https://github.com/niyunjie/Data-Driven-Periodic-Orbit-Stabilization-of-Nonlinear-Systems-via-Koopman-SafEDMD/tree/old)

## From a periodic orbit to a fixed point

For the Hopf example below, the target is the unit circle. Each time the trajectory crosses the positive horizontal axis upwards, measure its signed displacement from $(1,0)$. Choose a scalar input and hold it until the next crossing. As the displacement approaches zero, the state keeps moving around the circle.

<p align="center">
  <img src="docs/figures/phase.png" width="49%" alt="Five controlled trajectories approach the black unit circle from inside and outside.">
  <img src="docs/figures/convergence.png" width="49%" alt="From the same starting displacement of 0.15, open-loop error grows and feedback reduces error to about one millionth after eight returns.">
</p>

*Five controlled trajectories approach the circle. Starting from an offset of 0.15, the open-loop error grows to 0.993 after eight returns while feedback reduces it to about one millionth. The illustration continues the uncontrolled trajectory beyond the local escape threshold.* [Eight returns](results/demo.csv)

Write $\xi_k$ for the displacement on the section and $v_k$ for the normalized input. A periodic orbit gives a fixed point of the return map. For periodically forced systems, the code samples once per forcing period at a fixed phase.

$$
\xi_{k+1}=F(\xi_k,v_k), \qquad F(0,0)=0.
$$

The [structured regression](src/model/fitPoincareSafedmd.m) first learns the zero-input dynamics, then fits the input terms from the remaining transitions. With lifted features $z=\Phi(\xi)$, the predictor is

$$
\widehat z_{k+1}=Az_k+B_0v_k+\widetilde B z_k v_k.
$$

[SafEDMD](https://doi.org/10.1016/j.automatica.2025.112732) motivates this separation. Its equilibrium stabilization framework uses fixed sampling intervals, proportional error bounds and robust controller synthesis. Here the time to a crossing can depend on state and input. The [gain routine](src/control/designController.m) uses pole placement and discrete LQR. Transferring the original stability guarantee would require a separate error analysis and controller design.

## Why the feedback coordinates matter

The quadratic lift adds products of the measured coordinates. These features cannot move independently. At every crossing the controller measures the section state again and recomputes the products.

The **full lifted gain** uses all coordinates in the design matrix $M=A+B_0K$. The **tangent gain** uses only the first-order dynamics on the physical section. To see the difference, let $C$ extract the measured coordinates and $L=D\Phi(0)$ lift a small displacement. The fitted closed-loop section derivative is $CML$. Its eigenvalues can differ from those of $M$.

| Rössler feedback design | Validation RMSE | Design radius | Fitted section radius | Simulated section radius | Successes |
|---|---:|---:|---:|---:|---:|
| Joint linear baseline | 0.05469 | 0.005 | 0.005 | 0.132 | 120/120 |
| Quadratic, full lifted gain | **0.04139** | 0.183 | **1.531** | **1.544** | **0/120** |
| Quadratic, tangent gain | **0.04139** | 0.006 | 0.006 | 0.014 | **120/120** |

Each radius is a spectral radius. The table averages the errors and radii over three follow-up fits and counts successes across their 120 shared starts. For the full gain the fitted section already predicts local expansion. A [finite-difference check](src/analysis/returnJacobian.m) on the nonlinear simulation confirms it. This check plays no role in gain selection.

Across all 28 cases, 81 of 84 full quadratic designs had a design radius below one. **In 48 of those 81, both section radii exceeded one.**

## Evidence across 28 cases

The [catalog](results/catalog.csv) includes 11 unstable radial or elliptical cycles, five classical oscillators, five forced responses and seven periodic orbits in chaotic systems. Several cases are parameter variants of the same equations.

Each case uses six data splits. Each split contains 240 training returns, 120 validation returns and 40 test starts shared by eight policies. This gives **6,720 matched starts and 53,760 nonlinear rollouts**. Three exploratory seeds (41, 137, 503) informed the design. The results below use the three follow-up seeds (701, 1009, 2027) only.

A strict success requires 12 returns without escape and final error below both the case tolerance and 10% of the initial error. The 40 starts in each split share a trained controller.

![Follow-up counts for four policies across all 28 cases, grouped by system family](docs/figures/followup.png)

- **Nine cases** already reached 120/120 in open loop.
- **Sixteen cases** went from 0/120 in open loop to 120/120 with both joint linear feedback and tangent feedback with input correction.
- **Halvorsen** showed a trade-off. Correcting the tangent input raised successes from 59 to 69 and escapes from 19 to 21.
- **Lorenz and forced Van der Pol** had zero strict successes under all eight policies. The [target check](src/data/checkReturnTarget.m) caught an incorrect forced Van der Pol reference in the original study. The updated reference passes the check, but the controllers still fail.

[All eight policies](results/followup.csv) · [Results by seed](results/comparison.csv) · [Individual rollouts](results/trials.csv)

### What is proved

For [eleven specified radial systems](verification/README.md), the known equations and fixed scalar gains give a uniform contraction bound on the listed intervals,

$$
\lvert \xi_{k+1}\rvert \leq 0.45\lvert \xi_k\rvert.
$$

The proof assumes ideal section measurements and event detection. It covers the frozen gains in [the verification data](verification/radial_inputs.csv). Retrained controllers, the quadratic demo and the chaotic cases require their own analysis. The [sampled Lyapunov margins](src/control/checkTheory.m) are numerical diagnostics.

## Run the study

Open the repository root in MATLAB and enter

```matlab
run
```

[run.m](run.m) runs the tests, Hopf example, target checks, matched comparisons, screening and supplemental experiments. It builds the data from the equations. No archived MAT files are required.

**Allow several hours for the full study.** The supplemental plan includes 672 refits. Follow progress in `output/status.txt`. After an interruption, enter `run` again to reuse compatible checkpoints. Fresh runs write to `output/` and leave the published CSVs in `results/` unchanged.

Tested with MATLAB R2023b. Parallel Computing Toolbox enables a thread pool. Serial execution uses the same seeds. The periodic point search includes a Newton fallback when `fsolve` is unavailable. Inside this folder the project launcher takes precedence over MATLAB's standard `run` command.

| Stage | Published data | Local output |
|---|---|---|
| Hopf demonstration | [Crossings and inputs](results/demo.csv) | `output/demo/` |
| Matched comparisons | [Targets](results/catalog.csv) · [Summary](results/comparison.csv) · [Trials](results/trials.csv) | `output/comparison/` |
| Dictionary and gain selection | [28 cases](results/rich.csv) · [168 candidates](results/dictionaries.csv) · [140 radius settings](results/radius.csv) | `output/v2/rich/` |
| Additional three-case budgets | [Small](results/quick.csv) · [Large](results/full.csv) | `output/v2/quick/` and `output/v2/full/` |
| Basin grids, saturation, sample size and noise | [Experiment plan](src/pipeline/supplementPlan.m) | `output/v2/supplemental/` |

Screening uses additional simulations to select dictionaries and gains, then evaluates the absolute error criterion. The [matched comparison](src/analysis/compareReturnModels.m) uses the stricter criterion above without a gain sweep. The full comparison and screening results are included here. The remaining supplemental studies have been tested at reduced scale.

## Check the saved results

Python 3.10+ and its standard library suffice. The first check reconstructs the paired outcomes and checks the screening tables. The second verifies the inequalities for the eleven fixed gains.

```sh
python verification/check_results.py
python verification/verify_radial.py
```

After a new MATLAB run, use `python verification/check_results.py output/comparison` to audit the new trials.

## Background and earlier work

- Strässer et al. [SafEDMD](https://doi.org/10.1016/j.automatica.2025.112732), *Automatica* (2026). [Authors' implementation](https://github.com/rstraesser/SafEDMD).
- Kruse, Just and Starke. [Trajectory-Based Stabilization of Periodic Orbits](https://doi.org/10.1137/24M171303X) (2025). This related approach computes gains directly from measured trajectories.
- The [`old` branch](https://github.com/niyunjie/Data-Driven-Periodic-Orbit-Stabilization-of-Nonlinear-Systems-via-Koopman-SafEDMD/tree/old) preserves the original code and manuscript. The [Chinese manuscript excerpt](docs/manuscript/dynamic.pdf) and [historical experiment notes](docs/archive/) document that earlier protocol.

[Source](src/) · [Tests](tests/) · [中文目录说明](docs/file_structure_zh.md) · [Apache License 2.0](LICENSE)
