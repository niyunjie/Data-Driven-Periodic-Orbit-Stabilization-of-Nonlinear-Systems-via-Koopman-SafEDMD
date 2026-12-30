function plan = supplementPlan()
%SUPPLEMENTPLAN Original experimental panels, preserving seed order.
plan.systems = {'unstable_hopf', 'unstable_hopf_strong', ...
           'unstable_ellipse_skew_shear', 'van_der_pol_mu2', ...
           'forced_duffing_hard', 'forced_pendulum', 'forced_vdp', ...
           'rossler_upo', 'rossler_upo_c8', ...
           'sprott_a_upo', 'halvorsen_upo', 'lorenz_upo'};
plan.sampleCounts = [20 40 80 160 320 640];
plan.noiseLevels = [0 0.0025 0.005 0.01 0.02 0.05 0.08 0.12];
plan.repeats = 4;
plan.selectionTrials = 12;
plan.theorySamples = 80;
plan.refitTrials = 45;
plan.feedbackTrials = 90;
plan.clipTrials = 100;
plan.vClips = [0.03 0.05 0.08 0.12 0.2 0.4 0.8 1.25 2.0];
plan.saturation = {'unstable_hopf','unstable_hopf_strong','forced_duffing_hard','rossler_upo_c8'};
plan.grids = {
    'unstable_hopf',              81, 2.20
    'unstable_hopf_strong',       81, 2.00
    'unstable_ellipse_skew_shear',81, 1.90
    'forced_duffing_hard',        31, 1.80
    'forced_pendulum',            31, 1.80
    'rossler_upo_c8',             29, 1.80
    'rossler_upo',                29, 1.80
    'sprott_a_upo',               25, 1.60
    'lorenz_upo',                 23, 1.35
    'halvorsen_upo',              23, 1.35
    };
end
