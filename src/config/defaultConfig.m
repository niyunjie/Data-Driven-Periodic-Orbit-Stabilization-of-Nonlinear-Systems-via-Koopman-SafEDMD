function cfg = defaultConfig(mode, rootDir)
%DEFAULTCONFIG Shared quick/full experiment configuration.

cfg = struct();
cfg.mode = char(mode);
cfg.rootDir = rootDir;
% Do not mix archived pre-check targets or previous screening scores with new runs.
cfg.outputRoot = fullfile(rootDir, 'output', 'v2');
cfg.outputDir = fullfile(cfg.outputRoot, cfg.mode);
cfg.figureDir = fullfile(cfg.outputDir, 'figures');
cfg.seed = 42;
cfg.systemNames = {'unstable_hopf', 'van_der_pol', 'forced_duffing'};
cfg.trainControls = [-1, 0, 1];
cfg.validationControlMax = 0.9;
cfg.ridge = 1e-7;
cfg.odeRelTol = 2e-6;
cfg.odeAbsTol = 1e-8;
cfg.maxSampleAttemptsFactor = 8;
cfg.vClip = 1.25;
cfg.riccatiMaxIter = 600;
cfg.riccatiTol = 1e-8;
cfg.lyapMaxIter = 3000;
cfg.lyapTol = 1e-9;
cfg.gainScales = [0.45, 0.7, 1.0, 1.25];
cfg.minTheoryDenom = 1e-10;
cfg.radiusScales = [0.5, 0.75, 1.0, 1.25, 1.5];
cfg.nRadiusTrials = 24;

switch lower(cfg.mode)
    case 'quick'
        cfg.nValDefault = 140;
        cfg.nSelectTrials = 10;
        cfg.nTheorySamples = 60;
        cfg.nTrialsDefault = 60;
        cfg.nStepsDefault = 16;
        cfg.richDictionaries = false;
    case 'rich'
        cfg.systemNames = {'unstable_hopf', 'unstable_hopf_shear', 'unstable_hopf_fast', ...
            'unstable_hopf_slow', 'unstable_hopf_strong', 'unstable_hopf_reverse_shear', ...
            'unstable_ellipse', 'unstable_ellipse_shear', 'unstable_ellipse_flat', ...
            'unstable_ellipse_skew', 'unstable_ellipse_skew_shear', ...
            'van_der_pol', 'van_der_pol_mu05', 'van_der_pol_mu2', 'rayleigh', 'rayleigh_mu2', ...
            'forced_duffing', 'forced_duffing_hard', 'forced_duffing_soft', ...
            'forced_vdp', 'forced_pendulum', ...
            'lorenz_upo', 'rossler_upo', 'rossler_upo_c6', 'rossler_upo_c8', ...
            'rossler_upo_a15', 'halvorsen_upo', 'sprott_a_upo'};
        cfg.nValDefault = 260;
        cfg.nSelectTrials = 18;
        cfg.nTheorySamples = 120;
        cfg.nTrialsDefault = 120;
        cfg.nStepsDefault = 22;
        cfg.richDictionaries = true;
        cfg.gainScales = [0.35, 0.5, 0.7, 0.9, 1.0, 1.15, 1.3];
        cfg.nRadiusTrials = 36;
    case 'full'
        cfg.nValDefault = 900;
        cfg.nSelectTrials = 45;
        cfg.nTheorySamples = 350;
        cfg.nTrialsDefault = 350;
        cfg.nStepsDefault = 28;
        cfg.richDictionaries = true;
        cfg.gainScales = [0.35, 0.5, 0.7, 0.9, 1.0, 1.15, 1.3];
    otherwise
        error('Unknown mode: %s', cfg.mode);
end
end
