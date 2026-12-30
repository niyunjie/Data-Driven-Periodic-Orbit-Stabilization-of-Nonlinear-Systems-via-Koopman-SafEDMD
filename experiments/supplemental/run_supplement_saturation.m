clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

cfg = defaultConfig('rich', rootDir);
cfg.outputDir = fullfile(cfg.outputRoot, 'supplemental');
cfg.figureDir = fullfile(cfg.outputDir, 'figures');
ensureDir(cfg.outputDir);
ensureDir(cfg.figureDir);
ensureDir(fullfile(cfg.outputDir, 'tables'));

systems = {'unstable_hopf', 'unstable_hopf_strong', ...
           'forced_duffing_hard', 'rossler_upo_c8'};
vClips = [0.03, 0.05, 0.08, 0.12, 0.2, 0.4, 0.8, 1.25, 2.0];
rows = {};

for s = 1:numel(systems)
    S = load(fullfile(cfg.outputRoot, 'rich', [systems{s} '_result.mat']), 'result');
    base = S.result;
    sys = base.system;
    fprintf('\nSaturation sweep: %s\n', sys.name);
    for i = 1:numel(vClips)
        cfgRun = cfg;
        cfgRun.vClip = vClips(i);
        sim = simulateClosedLoop(sys, base.selected.dict, base.selected.model, ...
            base.selected.K, cfgRun, 100, sys.nSteps, sys.testRadius, ...
            cfg.seed + 6100*s, false);
        row = base.summary;
        row.vClip = vClips(i);
        if row.maxInputBound > cfgRun.vClip
            row.diagnosticStatus = "input_bound_exceeded";
            row.smallGainMargin = NaN;
        end
        row.closedSuccess = sim.successRate;
        row.closedEscape = sim.escapeRate;
        row.closedMedianFinal = sim.medianFinalNorm;
        row.saturation = sim.saturationRate;
        rows{end+1} = row; %#ok<AGROW>
        fprintf('  vClip=%.3f closed=%.2f sat=%.2f final=%.3g\n', ...
            vClips(i), sim.successRate, sim.saturationRate, sim.medianFinalNorm);
    end
end

T = struct2table([rows{:}]);
writetable(T, fullfile(cfg.outputDir, 'tables', 'control_saturation.csv'));
plotSupplementTables(T, cfg.figureDir, 'control_saturation', 'vClip', ...
    {'closedSuccess', 'closedMedianFinal', 'saturation'}, 'system');
save(fullfile(cfg.outputDir, 'control_saturation.mat'), 'T', 'systems', 'vClips', '-v7.3');
disp(T);
