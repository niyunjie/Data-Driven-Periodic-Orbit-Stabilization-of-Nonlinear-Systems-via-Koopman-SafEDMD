# Three-system screening run

The single [run](../run.m) command includes this three-case screening stage. It produces figures, MAT files and a summary under `output/v2/quick/`. See the [saved CSV](../results/quick.csv) from MATLAB R2023b.

The screening run uses held-out return data and short nonlinear simulations to select a dictionary and gain scale. It then evaluates open and closed loop on paired initial states. Success here uses the absolute error threshold. The [matched comparison](../README.md#evidence-across-28-cases) has a stricter endpoint and omits the gain sweep.

| System | Dictionary | Gain scale | Open success | Closed success | Design spectral radius | Sampled margin |
|---|---|---:|---:|---:|---:|---:|
| Unstable Hopf | linear | 1.25 | 0% | 100% | 0.2749 | 78.3332 |
| Van der Pol | linear | 0.45 | 100% | 100% | 0.0009 | 44.9999 |
| Forced Duffing | linear | 1.25 | 100% | 100% | 0.2604 | 48.4620 |

Only the Hopf case switches from zero to full success. The other two targets already attract their uncontrolled starts under this criterion. Each margin uses 60 deterministic probes, including boundary points. A finite set of probes cannot establish a uniform error bound. The margin depends on the chosen weights and should not rank systems.

For the underlying computations see [candidate selection](../src/control/evaluateGainScales.m), [diagnostic checks](../src/control/checkTheory.m) and [nonlinear evaluation](../src/analysis/screenSystem.m).
