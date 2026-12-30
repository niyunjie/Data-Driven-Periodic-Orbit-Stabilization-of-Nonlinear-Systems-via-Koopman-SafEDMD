# What changes when the measured state is lifted again?

[Project](../README.md) · [Summary CSV](../results/comparison.csv) · [All rollouts](../results/trials.csv) · [Reproduction script](../run.m)

## 1. Define the target before learning

Let $p$ be a periodic point on a transverse section with local coordinates $\xi=0$ at $p$. Fix the direction of crossing and the number of crossings per return. At each return, hold the physical input $u=\beta v$ until the next designated crossing. For the forced oscillator, sample at a fixed forcing phase instead. In both cases the control task is to stabilize

$$
\xi_{k+1}=F(\xi_k,v_k), \qquad F(0,0)=0,\qquad |v_k|\le 1.25 .
$$

The ODE supplies the training transitions, the target and the evaluation environment. The regression and gain design use the transitions, dictionary and design weights. Tests integrate the [nonlinear dynamics](../src/systems/makeSystem.m) with [ode45](../src/data/poincareReturn.m), using relative tolerance $2\times 10^{-6}$ and absolute tolerance $10^{-8}$. The numerical target check rejects a failed return or a defect exceeding the smaller of $10^{-3}$ times the test radius and ten times the sum of the absolute and state-scaled relative tolerances. This [acceptance rule](../src/data/checkReturnTarget.m) does not bound global integration error.

**A failure caught by this check.** The old forced Van der Pol reference came from 120 forward periods. One more period moved it by about 2.443, much larger than the 0.10 test radius. A backward integration now seeds a Newton solve of the periodicity equation. The new phase-zero reference is approximately $(-0.0958883,-0.4315269)$ and the defect is $2.38\times10^{-13}$. All eight policies still fail in the follow-up comparison. The original measurements around the wrong point cannot diagnose control performance at the corrected orbit.

## 2. Identify once and vary the controller

Use either $z=\xi$ or the quadratic lift $z=\Phi(\xi)=[\xi^\top,\psi_2(\xi)^\top]^\top$, where $\psi_2$ contains each degree-two monomial once. The model has no intercept. [Structured regression](../src/model/fitPoincareSafedmd.m) fits $A$ on zero-input transitions, then regresses the remaining residuals onto $[v,vz^\top]^\top$ for nonzero inputs. All regressions use ridge parameter $10^{-7}$.

$$
\widehat z^+=Az+B_0v+\widetilde Bzv .
$$

| CSV method | Predictor | Policy before clipping |
|---|---|---|
| `open` | None | $v=0$ |
| `joint_linear` | Joint regression of $\xi^+$ on $(\xi,v)$ | $K_x\xi$ |
| `staged_linear` | Zero-input $A$, then additive $B_0$ alone | $K_x\xi$ |
| `bilinear` | Structured fit with $z=\xi$ | $K_x\xi$ |
| `projected` | Same as `bilinear` | Correct the nominal input with the bilinear term |
| `quadratic` | Structured quadratic lift | Design in all lifted coordinates and apply $K\Phi(\xi)$ |
| `tangent` | Same as `quadratic` | Design on the leading state block and apply $K_x\xi$ |
| `tangent_projected` | Same as `quadratic` | Correct the tangent input with the nonlinear terms |

The [additive baselines](../src/model/fitReturnBaseline.m) distinguish the effect of staged fitting from the effect of bilinear terms. The [gain routine](../src/control/designController.m) considers SISO pole placement and iterative discrete LQR and selects the valid candidate with smaller nominal spectral radius. It has a coordinate-based fallback. The comparison uses the base gain without a gain-scale sweep. The subsequent screening stages use nonlinear rollouts to choose dictionaries and scales.

### Three different spectral radii

Let $C=[I\;0]$ extract the state rows. At the origin, $L=D\Phi(0)=C^\top$ because the quadratic terms have zero derivative. For a full lifted gain $K$, define $M=A+B_0K$. The bilinear term has zero first derivative under feedback with $v(0)=0$.

1. **Design** (`rhoAK`). For the full gain this is $\rho(M)$. For the tangent gain the design matrix is $A_x+b_0K_x$, where $A_x=CAL$ and $b_0=CB_0$.
2. **Fitted section** (`rhoSectionFit`). Each crossing gives a new physical state, which is lifted again. The derivative of the fitted state update is $CML$, so the fitted section radius is $\rho(CML)$. For tangent designs use $K=[K_x\;0]$.
3. **Simulated section** (`plantRhoFD`). [Central differences](../src/analysis/returnJacobian.m) estimate $[D_\xi F\ D_vF]$ at zero. Multiply by $[I\;(KL)^\top]^\top$ and take the spectral radius. This calculation only diagnoses a gain. It never selects one. The saved second estimate (`plantRhoFDhalf`) halves the step from $10^{-4}$ to $5\times10^{-5}$.

In an exact lifted map preserving the feature manifold to first order, $(I-LC)ML=0$. Its spectral norm (`tangentDefect`) measures how much the fitted derivative violates that condition. It depends on the scaling of the features. If the defect vanishes then $ML=L(CML)$, so each section eigenvalue is also an eigenvalue of $M$. Without this invariance, a Schur matrix can have an unstable leading block. For example,

$$
M=\begin{bmatrix}1.2 & -1.2\\1.2 & -1.2\end{bmatrix}
\quad\Longrightarrow\quad M^2=0,\qquad CML=1.2
$$

for $C=[1\;0]$ and $L=C^\top$. This example explains a possible mechanism. The simulated derivative still needs a separate check for model error.

### Optional bounded input correction

With $v_0=K_x\xi$, define $b=b_0+C\widetilde B z$ and $h=CAz-A_x\xi$. The fitted section update is $A_x\xi+h+bv$. To approach the nominal target $A_x\xi+b_0v_0$, minimize

$$
\|h+bv-b_0v_0\|_Q^2+R(v-v_0)^2,\qquad |v|\le 1.25.
$$

Here $Q$ is the state weight and $R>0$ the input weight. The scalar objective is strictly convex. [projectedInput.m](../src/control/projectedInput.m) computes the unconstrained minimizer and the [simulator](../src/control/simulateClosedLoop.m) clips it to the interval.

$$
v^\star=\operatorname{clip}_{[-1.25,1.25]}
\left(\frac{b^\top Q(b_0v_0-h)+Rv_0}{b^\top Qb+R}\right).
$$

Since $h=O(\|\xi\|^2)$ and $b-b_0=O(\|\xi\|)$, the correction is second order near zero. It can change finite-amplitude behavior while preserving the local gain. The derivation relies on the specific feature derivative above and does not automatically extend to centered radial basis functions.

## 3. Reproduce the comparison

Enter `run` in MATLAB from the repository root. Read `output/comparison/summary.csv` and `trials.csv` for the new run. The [comparison code](../src/analysis/compareReturnModels.m) reuses the same data within each system and seed. Adding the tangent policies was motivated by exploratory seeds **41, 137, 503**. The follow-up counts use **701, 1009, 2027** only. Both groups are retained in the CSVs. The section derivative diagnostics were added to explain the outcomes. They were excluded from training and tuning.

The [catalog](../results/catalog.csv) records section dimension, observed return time, orientation, target defect and scales for all 28 cases. The following five entries correspond to the original note. In the fixed-time case the positive speed is the phase rate. The separate Thomas search found no converged point on the chosen section and is excluded from the benchmark.

| System | Section dimension | Training radius | Test radius | Escape radius | Absolute tolerance for success | Input scale $\beta$ |
|---|---:|---:|---:|---:|---:|---:|
| Hopf | 1 | 0.22 | 0.18 | 0.75 | 0.018 | 0.040 |
| Skewed ellipse with shear | 1 | 0.18 | 0.13 | 0.90 | 0.022 | 0.070 |
| Rössler | 2 | 0.30 | 0.15 | 5.00 | 0.060 | 0.450 |
| Halvorsen | 2 | 0.08 | 0.035 | 6.00 | 0.060 | 0.080 |
| Forced Van der Pol | 2 | 0.14 | 0.10 | 2.20 | 0.045 | 0.025 |

- **Training.** [Sample](../src/data/sampleDataset.m) uniformly from the interval or disk. Collect 80 accepted returns at each of $v=-1,0,1$ with seed offsets 10, 20, 30. Rejected returns include failures and endpoints outside the escape region. The summary records attempts. The fitted distribution is conditional on acceptance.
- **Validation.** Use 120 fresh accepted transitions with uniform $v\in[-0.9,0.9]$ and seed offset 77. `valXiRmse` is the square root of the mean squared Euclidean error in the state rows. This one-step check does not cover the entire command range.
- **Evaluation.** With seed offset 10,000, simulate all policies from the same 40 section points for 12 returns. A missing return, nonfinite state or returned norm above the escape radius ends a trial as a failure. `successCount` uses the absolute threshold. `reducedCount` additionally requires $\|\xi_{12}\|<0.1\|\xi_0\|$. The tables use this stricter count. For Halvorsen even the largest possible starting norm lies below the absolute tolerance.
- **Effort.** `sumV2` sums squared normalized commands over completed trajectories. Flight times may vary, so this quantity differs from integrated physical energy. `medianSumV2Reduced` conditions on strict successes. `saturationRate` uses attempted actions as its denominator.

## 4. Results on follow-up seeds

Each cell counts strict successes out of 120 matched initial states. The [machine-readable table](../results/followup.csv) groups the 28 cases in the same order as the catalog. Related parameter variants share a model family.

| System | Open | Joint | Staged | Bilinear | Projected | Quadratic | Tangent | Tangent projected |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `unstable_hopf` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_hopf_shear` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_hopf_fast` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_hopf_slow` | 0 | 120 | 120 | 120 | 120 | 3 | 120 | 120 |
| `unstable_hopf_strong` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_hopf_reverse_shear` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_ellipse` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_ellipse_shear` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_ellipse_flat` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_ellipse_skew` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `unstable_ellipse_skew_shear` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `van_der_pol` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `van_der_pol_mu05` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `van_der_pol_mu2` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `rayleigh` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `rayleigh_mu2` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `forced_duffing` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `forced_duffing_hard` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `forced_duffing_soft` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `forced_vdp` | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `forced_pendulum` | 120 | 120 | 120 | 120 | 120 | 120 | 120 | 120 |
| `lorenz_upo` | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| `rossler_upo` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `rossler_upo_c6` | 0 | 120 | 120 | 120 | 120 | 2 | 120 | 120 |
| `rossler_upo_c8` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |
| `rossler_upo_a15` | 0 | 120 | 120 | 120 | 120 | 110 | 120 | 120 |
| `halvorsen_upo` | 0 | 67 | 67 | 64 | 70 | 0 | 59 | 69 |
| `sprott_a_upo` | 0 | 120 | 120 | 120 | 120 | 0 | 120 | 120 |

### Rössler as a diagnostic example

The first four numbers are arithmetic means of the three seed-level metrics, and the last column sums strict successes.

| Method | Validation RMSE | Design $\rho$ | Fitted section $\rho$ | Simulated $\rho$ | Successes |
|---|---:|---:|---:|---:|---:|
| `joint_linear` | 0.05469 | 0.00535 | 0.00535 | 0.13194 | 120 |
| `staged_linear` | 0.04979 | 0.00573 | 0.00573 | 0.03108 | 120 |
| `bilinear` or `projected` | 0.04529 | 0.00573 | 0.00573 | 0.02991 | 120 |
| `quadratic` | 0.04139 | 0.18325 | **1.53143** | **1.54392** | 0 |
| `tangent` or `tangent_projected` | 0.04139 | 0.00557 | 0.00557 | 0.01445 | 120 |

The quadratic predictor reduces one-step error relative to the joint linear baseline. With the full gain, its fitted section derivative already shows expansion. This warning is visible without differentiating the plant. The tangent design recovers the same success count as the linear baseline. Both methods using a correction have the same local derivative as their uncorrected versions.

### What changes with 28 cases

Of 84 full quadratic designs across the three follow-up seeds, 81 had a design radius below one. For **48 of those 81**, both the fitted section and the simulated section had a radius above one. These include all 15 fits from the original five cases. For 33 the two section radii were below one. Three additional designs exceeded one on all three metrics.

Section diagnostics can also miss a poor plant model. With tangent feedback on forced Van der Pol the mean fitted section radius is 0.131 and the simulated value is 3.267. Across all six splits, halving the finite-difference step changed the simulated radii by at most 0.00632 in absolute value, with the largest change on Lorenz. None crossed one when the step was halved. This is a sensitivity check within the same simulator. The open Sprott A radius is numerically close to one and should be interpreted with care.

### Limits of the comparison

On **Halvorsen**, correcting the tangent command converted ten failures to successes and lost no previously successful starts. Escapes nevertheless increased from 19 to 21. The projected state-coordinate model reached 70 successes and 16 escapes. Across **forced Van der Pol** all methods escaped on every follow-up start. **Lorenz** also yielded no strict successes, although some trials finished without escaping. Nine cases already achieved 120/120 in open loop. Joint linear and corrected tangent feedback both reached 120/120 on 25 cases. Their total counts differed by just two starts on Halvorsen. These observations concern three fitted controllers per method and system. The 120 starts per row share training sets and controllers. They cannot establish a population success rate or universal method ranking.

## 5. Scope of the stability argument

[SafEDMD](https://arxiv.org/abs/2402.03145) motivates the separation of autonomous dynamics, input terms and a proportional residual. Its fixed sampling time and robust feedback construction differ from the return-map regression and gain selection here. [Kruse, Just and Starke](https://doi.org/10.1137/24M171303X) also study data-driven periodic-orbit stabilization, computing gains directly from trajectories. The comparison here isolates gain design for an explicitly fitted return model.

For a linear lifted policy, a Lyapunov argument requires a bound on the **entire** perturbation relative to $\|z\|$ over the claimed region. If $M^\top PM-P=-Q$ with $P,Q\succ0$ and $\|e(z)\|\le\epsilon\|z\|$ in $z^+=Mz+e(z)$, then

$$
\Delta V\le -\big(\lambda_{\min}(Q)-2\|M^\top P\|\epsilon-\|P\|\epsilon^2\big)\|z\|^2.
$$

The [screening diagnostic](../src/control/checkTheory.m) combines a bound on the bilinear term with a **sampled** residual ratio. Screening uses first transitions of selection trials. Final reporting uses a separate deterministic set including the boundary. Invalid probes, a failed Lyapunov solve, a non-Schur design or an input bound beyond the clip limit prevent a positive result. Even a positive sampled margin leaves the uniform residual inequality unproved.

For an event-triggered orbit one must also justify a common transverse return branch, bounded flight times, admissible inputs, an invariant neighborhood and control of inter-return motion. The [radial comparison proof](../verification/README.md) handles these points separately for eleven fixed linear gains using known equations. The fitted quadratic feedback has simulation evidence only.
