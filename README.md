# Koopman-SafEDMD Periodic-Orbit Experiments

This folder contains MATLAB experiments for Chapter 5 of `dynamic.pdf`.

The code learns a local Poincare return model with SafEDMD-style lifted dictionaries, designs a lifted section feedback law, checks the paper's Schur and Lyapunov small-gain diagnostics, and validates the controller on the original nonlinear system.

## Entry Points

- `run_quick.m`: reduced-size experiments for fast iteration.
- `run_rich.m`: full rich suite using the current system list.
- `run_full.m`: larger experiments using the same pipeline.
- `experiments/run_rich_unstable_cycles.m`: main unstable-periodic-orbit category.
- `experiments/run_rich_classical.m`: Van der Pol and Rayleigh category.
- `experiments/run_rich_forced.m`: forced-response category.
- `experiments/run_rich_chaotic.m`: chaotic-attractor UPO category.
- `experiments/run_rich_more.m`: only the extra rich systems added after the first rich run.
- `experiments/rebuild_rich_summary.m`: rebuilds global summaries from saved per-system `.mat` results.
- `experiments/run_supplement_all.m`: runs all supplemental robustness and diagnostic experiments.
- `experiments/run_supplement_dictionary_ablation.m`: compares dictionary candidates from saved rich runs.
- `experiments/run_supplement_saturation.m`: sweeps actuator/control saturation limits.
- `experiments/run_supplement_basin_grid.m`: scans section-space attraction basins.
- `experiments/run_supplement_data_sensitivity.m`: retrains controllers under different data sizes.
- `experiments/run_supplement_noise.m`: retrains under data noise and simulates noisy feedback.

## Folder Structure

- `experiments/`: runnable experiment scripts.
- `src/config/`: quick/rich/full configuration.
- `src/systems/`: nonlinear systems and target periodic-orbit definitions.
- `src/data/`: Poincare return sampling and integration.
- `src/dictionaries/`: lifted dictionary construction.
- `src/model/`: Poincare-SafEDMD fitting and validation.
- `src/control/`: controller design, theory checks, closed-loop simulation.
- `src/analysis/`: supplemental robustness, ablation, basin-scan, and plotting utilities.
- `src/plotting/`: figure generation.
- `src/utils/`: small helpers.
- `docs/`: result notes and interpretation for the paper.
- `output/quick/`: quick-mode `.mat`, `.csv`, and figures.
- `output/rich/`: rich-mode `.mat`, `.csv`, and categorized figures.
- `output/supplemental/`: supplemental robustness and diagnostic tables/figures.

See `docs/file_structure_zh.md` for the Chinese project-structure guide.

## Current Rich Systems

The rich suite currently contains 28 systems:

- `unstable_cycles` positive main evidence: `unstable_hopf`, `unstable_hopf_shear`, `unstable_hopf_fast`, `unstable_hopf_slow`, `unstable_hopf_strong`, `unstable_hopf_reverse_shear`, `unstable_ellipse`, `unstable_ellipse_shear`, `unstable_ellipse_flat`, `unstable_ellipse_skew`, `unstable_ellipse_skew_shear`.
- `chaotic_upo`: `rossler_upo`, `rossler_upo_c6`, `rossler_upo_c8`, and `rossler_upo_a15` are certified positive examples; `sprott_a_upo` is simulation-positive but lacks a positive small-gain certificate; `halvorsen_upo` and `lorenz_upo` are retained as diagnostic/challenge cases.
- `classical_oscillators`: `van_der_pol`, `van_der_pol_mu05`, `van_der_pol_mu2`, `rayleigh`, `rayleigh_mu2`.
- `forced_response`: `forced_duffing`, `forced_duffing_hard`, `forced_duffing_soft`, `forced_pendulum`; `forced_vdp` is retained as a diagnostic failure.

The current rich summary is in `docs/rich_results_summary.md`.
The supplemental robustness summary is in `docs/supplemental_results_summary.md`.
The Chinese figure guide is in `docs/figure_guide_zh.md`.
Category-specific Chinese notes are in `docs/unstable_cycles_notes.md`, `docs/classical_oscillators_notes.md`, `docs/forced_response_notes.md`, and `docs/chaotic_upo_notes.md`.


```
cycle
├─ docs
│  ├─ chaotic_upo_notes.md
│  ├─ chapter3_4_talk_guide.md
│  ├─ classical_oscillators_notes.md
│  ├─ figure_guide_zh.md
│  ├─ file_structure_zh.md
│  ├─ forced_response_notes.md
│  ├─ quick_results_summary.md
│  ├─ rich_results_summary.md
│  ├─ supplemental_results_summary.md
│  ├─ system_catalog_zh.md
│  └─ unstable_cycles_notes.md
├─ dynamic.pdf
├─ experiments
│  ├─ rebuild_rich_summary.m
│  ├─ run_quick_duffing.m
│  ├─ run_quick_hopf.m
│  ├─ run_quick_vanderpol.m
│  ├─ run_rich_chaotic.m
│  ├─ run_rich_chaotic_extra.m
│  ├─ run_rich_classical.m
│  ├─ run_rich_forced.m
│  ├─ run_rich_more.m
│  ├─ run_rich_unstable_cycles.m
│  ├─ run_supplement_all.m
│  ├─ run_supplement_basin_grid.m
│  ├─ run_supplement_data_sensitivity.m
│  ├─ run_supplement_dictionary_ablation.m
│  ├─ run_supplement_noise.m
│  └─ run_supplement_saturation.m
├─ output
│  ├─ quick
│  │  ├─ figures
│  │  │  ├─ forced_duffing_control.png
│  │  │  ├─ forced_duffing_convergence.png
│  │  │  ├─ forced_duffing_phase.png
│  │  │  ├─ summary_success.png
│  │  │  ├─ unstable_cycles
│  │  │  │  ├─ unstable_hopf_control.png
│  │  │  │  ├─ unstable_hopf_convergence.png
│  │  │  │  ├─ unstable_hopf_dictionary.png
│  │  │  │  ├─ unstable_hopf_original.png
│  │  │  │  ├─ unstable_hopf_phase.png
│  │  │  │  └─ unstable_hopf_radius_sweep.png
│  │  │  ├─ unstable_hopf_control.png
│  │  │  ├─ unstable_hopf_convergence.png
│  │  │  ├─ unstable_hopf_phase.png
│  │  │  ├─ van_der_pol_control.png
│  │  │  ├─ van_der_pol_convergence.png
│  │  │  └─ van_der_pol_phase.png
│  │  ├─ forced_duffing_result.mat
│  │  ├─ results.mat
│  │  ├─ results_summary.csv
│  │  ├─ tables
│  │  │  └─ unstable_hopf_radius_sweep.csv
│  │  ├─ unstable_hopf_result.mat
│  │  └─ van_der_pol_result.mat
│  ├─ rich
│  │  ├─ figures
│  │  │  ├─ chaotic_upo
│  │  │  │  ├─ halvorsen_upo_control.png
│  │  │  │  ├─ halvorsen_upo_convergence.png
│  │  │  │  ├─ halvorsen_upo_dictionary.png
│  │  │  │  ├─ halvorsen_upo_original.png
│  │  │  │  ├─ halvorsen_upo_phase.png
│  │  │  │  ├─ halvorsen_upo_radius_sweep.png
│  │  │  │  ├─ lorenz_upo_control.png
│  │  │  │  ├─ lorenz_upo_convergence.png
│  │  │  │  ├─ lorenz_upo_dictionary.png
│  │  │  │  ├─ lorenz_upo_original.png
│  │  │  │  ├─ lorenz_upo_phase.png
│  │  │  │  ├─ lorenz_upo_radius_sweep.png
│  │  │  │  ├─ rossler_upo_a15_control.png
│  │  │  │  ├─ rossler_upo_a15_convergence.png
│  │  │  │  ├─ rossler_upo_a15_dictionary.png
│  │  │  │  ├─ rossler_upo_a15_original.png
│  │  │  │  ├─ rossler_upo_a15_phase.png
│  │  │  │  ├─ rossler_upo_a15_radius_sweep.png
│  │  │  │  ├─ rossler_upo_c6_control.png
│  │  │  │  ├─ rossler_upo_c6_convergence.png
│  │  │  │  ├─ rossler_upo_c6_dictionary.png
│  │  │  │  ├─ rossler_upo_c6_original.png
│  │  │  │  ├─ rossler_upo_c6_phase.png
│  │  │  │  ├─ rossler_upo_c6_radius_sweep.png
│  │  │  │  ├─ rossler_upo_c8_control.png
│  │  │  │  ├─ rossler_upo_c8_convergence.png
│  │  │  │  ├─ rossler_upo_c8_dictionary.png
│  │  │  │  ├─ rossler_upo_c8_original.png
│  │  │  │  ├─ rossler_upo_c8_phase.png
│  │  │  │  ├─ rossler_upo_c8_radius_sweep.png
│  │  │  │  ├─ rossler_upo_control.png
│  │  │  │  ├─ rossler_upo_convergence.png
│  │  │  │  ├─ rossler_upo_dictionary.png
│  │  │  │  ├─ rossler_upo_original.png
│  │  │  │  ├─ rossler_upo_phase.png
│  │  │  │  ├─ rossler_upo_radius_sweep.png
│  │  │  │  ├─ sprott_a_upo_control.png
│  │  │  │  ├─ sprott_a_upo_convergence.png
│  │  │  │  ├─ sprott_a_upo_dictionary.png
│  │  │  │  ├─ sprott_a_upo_original.png
│  │  │  │  ├─ sprott_a_upo_phase.png
│  │  │  │  └─ sprott_a_upo_radius_sweep.png
│  │  │  ├─ classical_oscillators
│  │  │  │  ├─ rayleigh_control.png
│  │  │  │  ├─ rayleigh_convergence.png
│  │  │  │  ├─ rayleigh_dictionary.png
│  │  │  │  ├─ rayleigh_mu2_control.png
│  │  │  │  ├─ rayleigh_mu2_convergence.png
│  │  │  │  ├─ rayleigh_mu2_dictionary.png
│  │  │  │  ├─ rayleigh_mu2_original.png
│  │  │  │  ├─ rayleigh_mu2_phase.png
│  │  │  │  ├─ rayleigh_mu2_radius_sweep.png
│  │  │  │  ├─ rayleigh_original.png
│  │  │  │  ├─ rayleigh_phase.png
│  │  │  │  ├─ rayleigh_radius_sweep.png
│  │  │  │  ├─ van_der_pol_control.png
│  │  │  │  ├─ van_der_pol_convergence.png
│  │  │  │  ├─ van_der_pol_dictionary.png
│  │  │  │  ├─ van_der_pol_mu05_control.png
│  │  │  │  ├─ van_der_pol_mu05_convergence.png
│  │  │  │  ├─ van_der_pol_mu05_dictionary.png
│  │  │  │  ├─ van_der_pol_mu05_original.png
│  │  │  │  ├─ van_der_pol_mu05_phase.png
│  │  │  │  ├─ van_der_pol_mu05_radius_sweep.png
│  │  │  │  ├─ van_der_pol_mu2_control.png
│  │  │  │  ├─ van_der_pol_mu2_convergence.png
│  │  │  │  ├─ van_der_pol_mu2_dictionary.png
│  │  │  │  ├─ van_der_pol_mu2_original.png
│  │  │  │  ├─ van_der_pol_mu2_phase.png
│  │  │  │  ├─ van_der_pol_mu2_radius_sweep.png
│  │  │  │  ├─ van_der_pol_original.png
│  │  │  │  ├─ van_der_pol_phase.png
│  │  │  │  └─ van_der_pol_radius_sweep.png
│  │  │  ├─ forced_response
│  │  │  │  ├─ forced_duffing_control.png
│  │  │  │  ├─ forced_duffing_convergence.png
│  │  │  │  ├─ forced_duffing_dictionary.png
│  │  │  │  ├─ forced_duffing_hard_control.png
│  │  │  │  ├─ forced_duffing_hard_convergence.png
│  │  │  │  ├─ forced_duffing_hard_dictionary.png
│  │  │  │  ├─ forced_duffing_hard_original.png
│  │  │  │  ├─ forced_duffing_hard_phase.png
│  │  │  │  ├─ forced_duffing_hard_radius_sweep.png
│  │  │  │  ├─ forced_duffing_original.png
│  │  │  │  ├─ forced_duffing_phase.png
│  │  │  │  ├─ forced_duffing_radius_sweep.png
│  │  │  │  ├─ forced_duffing_soft_control.png
│  │  │  │  ├─ forced_duffing_soft_convergence.png
│  │  │  │  ├─ forced_duffing_soft_dictionary.png
│  │  │  │  ├─ forced_duffing_soft_original.png
│  │  │  │  ├─ forced_duffing_soft_phase.png
│  │  │  │  ├─ forced_duffing_soft_radius_sweep.png
│  │  │  │  ├─ forced_pendulum_control.png
│  │  │  │  ├─ forced_pendulum_convergence.png
│  │  │  │  ├─ forced_pendulum_dictionary.png
│  │  │  │  ├─ forced_pendulum_original.png
│  │  │  │  ├─ forced_pendulum_phase.png
│  │  │  │  ├─ forced_pendulum_radius_sweep.png
│  │  │  │  ├─ forced_vdp_control.png
│  │  │  │  ├─ forced_vdp_convergence.png
│  │  │  │  ├─ forced_vdp_dictionary.png
│  │  │  │  ├─ forced_vdp_original.png
│  │  │  │  ├─ forced_vdp_phase.png
│  │  │  │  └─ forced_vdp_radius_sweep.png
│  │  │  ├─ summary_success.png
│  │  │  ├─ summary_success_by_category.png
│  │  │  └─ unstable_cycles
│  │  │     ├─ unstable_ellipse_control.png
│  │  │     ├─ unstable_ellipse_convergence.png
│  │  │     ├─ unstable_ellipse_dictionary.png
│  │  │     ├─ unstable_ellipse_flat_control.png
│  │  │     ├─ unstable_ellipse_flat_convergence.png
│  │  │     ├─ unstable_ellipse_flat_dictionary.png
│  │  │     ├─ unstable_ellipse_flat_original.png
│  │  │     ├─ unstable_ellipse_flat_phase.png
│  │  │     ├─ unstable_ellipse_flat_radius_sweep.png
│  │  │     ├─ unstable_ellipse_original.png
│  │  │     ├─ unstable_ellipse_phase.png
│  │  │     ├─ unstable_ellipse_radius_sweep.png
│  │  │     ├─ unstable_ellipse_shear_control.png
│  │  │     ├─ unstable_ellipse_shear_convergence.png
│  │  │     ├─ unstable_ellipse_shear_dictionary.png
│  │  │     ├─ unstable_ellipse_shear_original.png
│  │  │     ├─ unstable_ellipse_shear_phase.png
│  │  │     ├─ unstable_ellipse_shear_radius_sweep.png
│  │  │     ├─ unstable_ellipse_skew_control.png
│  │  │     ├─ unstable_ellipse_skew_convergence.png
│  │  │     ├─ unstable_ellipse_skew_dictionary.png
│  │  │     ├─ unstable_ellipse_skew_original.png
│  │  │     ├─ unstable_ellipse_skew_phase.png
│  │  │     ├─ unstable_ellipse_skew_radius_sweep.png
│  │  │     ├─ unstable_ellipse_skew_shear_control.png
│  │  │     ├─ unstable_ellipse_skew_shear_convergence.png
│  │  │     ├─ unstable_ellipse_skew_shear_dictionary.png
│  │  │     ├─ unstable_ellipse_skew_shear_original.png
│  │  │     ├─ unstable_ellipse_skew_shear_phase.png
│  │  │     ├─ unstable_ellipse_skew_shear_radius_sweep.png
│  │  │     ├─ unstable_hopf_control.png
│  │  │     ├─ unstable_hopf_convergence.png
│  │  │     ├─ unstable_hopf_dictionary.png
│  │  │     ├─ unstable_hopf_fast_control.png
│  │  │     ├─ unstable_hopf_fast_convergence.png
│  │  │     ├─ unstable_hopf_fast_dictionary.png
│  │  │     ├─ unstable_hopf_fast_original.png
│  │  │     ├─ unstable_hopf_fast_phase.png
│  │  │     ├─ unstable_hopf_fast_radius_sweep.png
│  │  │     ├─ unstable_hopf_original.png
│  │  │     ├─ unstable_hopf_phase.png
│  │  │     ├─ unstable_hopf_radius_sweep.png
│  │  │     ├─ unstable_hopf_reverse_shear_control.png
│  │  │     ├─ unstable_hopf_reverse_shear_convergence.png
│  │  │     ├─ unstable_hopf_reverse_shear_dictionary.png
│  │  │     ├─ unstable_hopf_reverse_shear_original.png
│  │  │     ├─ unstable_hopf_reverse_shear_phase.png
│  │  │     ├─ unstable_hopf_reverse_shear_radius_sweep.png
│  │  │     ├─ unstable_hopf_shear_control.png
│  │  │     ├─ unstable_hopf_shear_convergence.png
│  │  │     ├─ unstable_hopf_shear_dictionary.png
│  │  │     ├─ unstable_hopf_shear_original.png
│  │  │     ├─ unstable_hopf_shear_phase.png
│  │  │     ├─ unstable_hopf_shear_radius_sweep.png
│  │  │     ├─ unstable_hopf_slow_control.png
│  │  │     ├─ unstable_hopf_slow_convergence.png
│  │  │     ├─ unstable_hopf_slow_dictionary.png
│  │  │     ├─ unstable_hopf_slow_original.png
│  │  │     ├─ unstable_hopf_slow_phase.png
│  │  │     ├─ unstable_hopf_slow_radius_sweep.png
│  │  │     ├─ unstable_hopf_strong_control.png
│  │  │     ├─ unstable_hopf_strong_convergence.png
│  │  │     ├─ unstable_hopf_strong_dictionary.png
│  │  │     ├─ unstable_hopf_strong_original.png
│  │  │     ├─ unstable_hopf_strong_phase.png
│  │  │     └─ unstable_hopf_strong_radius_sweep.png
│  │  ├─ forced_duffing_hard_result.mat
│  │  ├─ forced_duffing_result.mat
│  │  ├─ forced_duffing_soft_result.mat
│  │  ├─ forced_pendulum_result.mat
│  │  ├─ forced_vdp_result.mat
│  │  ├─ halvorsen_upo_result.mat
│  │  ├─ lorenz_upo_result.mat
│  │  ├─ rayleigh_mu2_result.mat
│  │  ├─ rayleigh_result.mat
│  │  ├─ results.mat
│  │  ├─ results_all.mat
│  │  ├─ results_summary.csv
│  │  ├─ results_summary_all.csv
│  │  ├─ rossler_upo_a15_result.mat
│  │  ├─ rossler_upo_c6_result.mat
│  │  ├─ rossler_upo_c8_result.mat
│  │  ├─ rossler_upo_result.mat
│  │  ├─ sprott_a_upo_result.mat
│  │  ├─ tables
│  │  │  ├─ forced_duffing_hard_radius_sweep.csv
│  │  │  ├─ forced_duffing_radius_sweep.csv
│  │  │  ├─ forced_duffing_soft_radius_sweep.csv
│  │  │  ├─ forced_pendulum_radius_sweep.csv
│  │  │  ├─ forced_vdp_radius_sweep.csv
│  │  │  ├─ halvorsen_upo_radius_sweep.csv
│  │  │  ├─ lorenz_upo_radius_sweep.csv
│  │  │  ├─ radius_sweep_all.csv
│  │  │  ├─ rayleigh_mu2_radius_sweep.csv
│  │  │  ├─ rayleigh_radius_sweep.csv
│  │  │  ├─ rossler_upo_a15_radius_sweep.csv
│  │  │  ├─ rossler_upo_c6_radius_sweep.csv
│  │  │  ├─ rossler_upo_c8_radius_sweep.csv
│  │  │  ├─ rossler_upo_radius_sweep.csv
│  │  │  ├─ sprott_a_upo_radius_sweep.csv
│  │  │  ├─ unstable_ellipse_flat_radius_sweep.csv
│  │  │  ├─ unstable_ellipse_radius_sweep.csv
│  │  │  ├─ unstable_ellipse_shear_radius_sweep.csv
│  │  │  ├─ unstable_ellipse_skew_radius_sweep.csv
│  │  │  ├─ unstable_ellipse_skew_shear_radius_sweep.csv
│  │  │  ├─ unstable_hopf_fast_radius_sweep.csv
│  │  │  ├─ unstable_hopf_radius_sweep.csv
│  │  │  ├─ unstable_hopf_reverse_shear_radius_sweep.csv
│  │  │  ├─ unstable_hopf_shear_radius_sweep.csv
│  │  │  ├─ unstable_hopf_slow_radius_sweep.csv
│  │  │  ├─ unstable_hopf_strong_radius_sweep.csv
│  │  │  ├─ van_der_pol_mu05_radius_sweep.csv
│  │  │  ├─ van_der_pol_mu2_radius_sweep.csv
│  │  │  └─ van_der_pol_radius_sweep.csv
│  │  ├─ unstable_ellipse_flat_result.mat
│  │  ├─ unstable_ellipse_result.mat
│  │  ├─ unstable_ellipse_shear_result.mat
│  │  ├─ unstable_ellipse_skew_result.mat
│  │  ├─ unstable_ellipse_skew_shear_result.mat
│  │  ├─ unstable_hopf_fast_result.mat
│  │  ├─ unstable_hopf_result.mat
│  │  ├─ unstable_hopf_reverse_shear_result.mat
│  │  ├─ unstable_hopf_shear_result.mat
│  │  ├─ unstable_hopf_slow_result.mat
│  │  ├─ unstable_hopf_strong_result.mat
│  │  ├─ van_der_pol_mu05_result.mat
│  │  ├─ van_der_pol_mu2_result.mat
│  │  └─ van_der_pol_result.mat
│  └─ supplemental
│     ├─ basin_grid_forced_duffing_hard.mat
│     ├─ basin_grid_forced_pendulum.mat
│     ├─ basin_grid_halvorsen_upo.mat
│     ├─ basin_grid_lorenz_upo.mat
│     ├─ basin_grid_rossler_upo.mat
│     ├─ basin_grid_rossler_upo_c8.mat
│     ├─ basin_grid_sprott_a_upo.mat
│     ├─ basin_grid_summary.mat
│     ├─ basin_grid_unstable_ellipse_skew_shear.mat
│     ├─ basin_grid_unstable_hopf.mat
│     ├─ basin_grid_unstable_hopf_strong.mat
│     ├─ control_saturation.mat
│     ├─ data_sensitivity.mat
│     ├─ dictionary_ablation.mat
│     ├─ figures
│     │  ├─ basin_grid_forced_duffing_hard.png
│     │  ├─ basin_grid_forced_pendulum.png
│     │  ├─ basin_grid_halvorsen_upo.png
│     │  ├─ basin_grid_lorenz_upo.png
│     │  ├─ basin_grid_rossler_upo.png
│     │  ├─ basin_grid_rossler_upo_c8.png
│     │  ├─ basin_grid_sprott_a_upo.png
│     │  ├─ basin_grid_unstable_ellipse_skew_shear.png
│     │  ├─ basin_grid_unstable_hopf.png
│     │  ├─ basin_grid_unstable_hopf_strong.png
│     │  ├─ control_saturation_closedMedianFinal.png
│     │  ├─ control_saturation_closedSuccess.png
│     │  ├─ control_saturation_saturation.png
│     │  ├─ data_sensitivity_closedSuccess.png
│     │  ├─ data_sensitivity_rhoAK.png
│     │  ├─ data_sensitivity_smallGainMargin.png
│     │  ├─ data_sensitivity_valXiRmse.png
│     │  ├─ dictionary_ablation_forced_duffing_hard.png
│     │  ├─ dictionary_ablation_forced_vdp.png
│     │  ├─ dictionary_ablation_halvorsen_upo.png
│     │  ├─ dictionary_ablation_lorenz_upo.png
│     │  ├─ dictionary_ablation_rossler_upo_c8.png
│     │  ├─ dictionary_ablation_sprott_a_upo.png
│     │  ├─ dictionary_ablation_unstable_ellipse_skew_shear.png
│     │  ├─ dictionary_ablation_unstable_hopf.png
│     │  ├─ dictionary_ablation_unstable_hopf_strong.png
│     │  ├─ feedback_measurement_noise_closedMedianFinal.png
│     │  ├─ feedback_measurement_noise_closedSuccess.png
│     │  ├─ feedback_measurement_noise_saturation.png
│     │  ├─ training_noise_closedSuccess.png
│     │  ├─ training_noise_smallGainMargin.png
│     │  └─ training_noise_valXiRmse.png
│     ├─ noise_robustness.mat
│     └─ tables
│        ├─ basin_grid_summary.csv
│        ├─ control_saturation.csv
│        ├─ data_sensitivity.csv
│        ├─ dictionary_ablation.csv
│        ├─ feedback_measurement_noise.csv
│        └─ training_noise.csv
├─ README.md
├─ run_full.m
├─ run_quick.m
├─ run_rich.m
└─ src
   ├─ analysis
   │  ├─ addDatasetNoise.m
   │  ├─ plotBasinGrid.m
   │  ├─ plotSupplementTables.m
   │  ├─ refitFromData.m
   │  ├─ runBasinGrid.m
   │  ├─ simulateClosedLoopMeasurementNoise.m
   │  └─ subsampleDataset.m
   ├─ config
   │  └─ defaultConfig.m
   ├─ control
   │  ├─ checkTheory.m
   │  ├─ chooseBestCandidate.m
   │  ├─ designController.m
   │  ├─ evaluateGainScales.m
   │  ├─ runRadiusSweep.m
   │  ├─ simulateClosedLoop.m
   │  ├─ simulateOpenLoop.m
   │  ├─ summarizeResult.m
   │  └─ writeRadiusSweep.m
   ├─ data
   │  ├─ integratePlanarEvent.m
   │  ├─ poincareReturn.m
   │  ├─ sampleDataset.m
   │  └─ sampleSectionXi.m
   ├─ dictionaries
   │  ├─ buildDictionary.m
   │  ├─ dictionaryCandidates.m
   │  ├─ liftData.m
   │  └─ rbfValues.m
   ├─ model
   │  ├─ fitPoincareSafedmd.m
   │  ├─ predictLift.m
   │  └─ validateModel.m
   ├─ plotting
   │  ├─ plotSuiteSummary.m
   │  └─ plotSystemResults.m
   ├─ runExperimentSuite.m
   ├─ runSingleSystem.m
   ├─ systems
   │  └─ makeSystem.m
   └─ utils
      ├─ buildSummaryTable.m
      ├─ chooseByMode.m
      ├─ ensureDir.m
      ├─ rebuildOutputSummary.m
      ├─ robustMedian.m
      ├─ robustPercentile.m
      └─ spectralRadius.m

```