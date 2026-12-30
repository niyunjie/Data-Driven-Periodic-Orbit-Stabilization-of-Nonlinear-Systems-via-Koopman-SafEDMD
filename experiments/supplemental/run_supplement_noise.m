clc;

rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

cfg = defaultConfig('rich', rootDir);
cfg.outputDir = fullfile(cfg.outputRoot, 'supplemental');
cfg.figureDir = fullfile(cfg.outputDir, 'figures');
cfg.nSelectTrials = 12;
cfg.nTheorySamples = 80;
ensureDir(cfg.outputDir);
ensureDir(cfg.figureDir);
tableDir = fullfile(cfg.outputDir, 'tables');
ensureDir(tableDir);

systems = {'unstable_hopf', 'unstable_hopf_strong', ...
           'unstable_ellipse_skew_shear', 'van_der_pol_mu2', ...
           'forced_duffing_hard', 'forced_pendulum', 'forced_vdp', ...
           'rossler_upo', 'rossler_upo_c8', ...
           'sprott_a_upo', 'halvorsen_upo', 'lorenz_upo'};
noiseLevels = [0, 0.0025, 0.005, 0.01, 0.02, 0.05, 0.08, 0.12];
nRepeats = 4;
trainCsv = fullfile(tableDir, 'training_noise.csv');
measCsv = fullfile(tableDir, 'feedback_measurement_noise.csv');
matFile = fullfile(cfg.outputDir, 'noise_robustness.mat');
Ttrain = readExistingTable(trainCsv);
Tmeas = readExistingTable(measCsv);

for s = 1:numel(systems)
    S = load(fullfile(cfg.outputRoot, 'rich', [systems{s} '_result.mat']), 'result');
    base = S.result;
    sys = base.system;
    fprintf('\nNoise robustness: %s\n', sys.name);

    for i = 1:numel(noiseLevels)
        level = noiseLevels(i);
        for r = 1:nRepeats
            if hasNoiseRow(Ttrain, sys.name, level, r)
                fprintf('  train noise=%.4f rep=%d already done, skipping.\n', level, r);
                continue;
            end
            dataNoisy = addDatasetNoise(base.data, sys, level, cfg.seed + 3000*s + 100*i + r, false);
            opts = struct('nTrials', 45, 'nSteps', sys.nSteps, ...
                'radius', sys.testRadius, 'seed', cfg.seed + 4000*s + 100*i + r, ...
                'estimateResidual', true);
            fit = refitFromData(sys, cfg, dataNoisy, opts);
            row = fit.summary;
            row.noiseLevel = level;
            row.repeat = r;
            row.noiseType = string('training_snapshot');
            Ttrain = appendRow(Ttrain, row);
            writetable(Ttrain, trainCsv);
            save(matFile, 'Ttrain', 'Tmeas', 'systems', 'noiseLevels', 'nRepeats', '-v7.3');
            fprintf('  train noise=%.3f rep=%d closed=%.2f margin=%.3g rmse=%.3g\n', ...
                level, r, row.closedSuccess, row.smallGainMargin, row.valXiRmse);
        end

        if hasNoiseRow(Tmeas, sys.name, level, 0)
            fprintf('  feedback noise=%.4f already done, skipping.\n', level);
            continue;
        end
        sim = simulateClosedLoopMeasurementNoise(sys, base.selected.dict, base.selected.model, ...
            base.selected.K, cfg, 90, sys.nSteps, sys.testRadius, ...
            cfg.seed + 5000*s + i, level);
        row = base.summary;
        row.noiseLevel = level;
        row.repeat = 0;
        row.noiseType = string('feedback_measurement');
        if level > 0
            row.diagnosticStatus = "not_evaluated_with_noise";
            row.smallGainMargin = NaN;
        end
        row.closedSuccess = sim.successRate;
        row.closedEscape = sim.escapeRate;
        row.closedMedianFinal = sim.medianFinalNorm;
        row.saturation = sim.saturationRate;
        Tmeas = appendRow(Tmeas, row);
        writetable(Tmeas, measCsv);
        save(matFile, 'Ttrain', 'Tmeas', 'systems', 'noiseLevels', 'nRepeats', '-v7.3');
        fprintf('  feedback noise=%.3f closed=%.2f final=%.3g\n', ...
            level, sim.successRate, sim.medianFinalNorm);
    end
end

plotSupplementTables(Ttrain, cfg.figureDir, 'training_noise', 'noiseLevel', ...
    {'closedSuccess', 'valXiRmse', 'smallGainMargin'}, 'system');
plotSupplementTables(Tmeas, cfg.figureDir, 'feedback_measurement_noise', 'noiseLevel', ...
    {'closedSuccess', 'closedMedianFinal', 'saturation'}, 'system');
save(matFile, 'Ttrain', 'Tmeas', 'systems', 'noiseLevels', 'nRepeats', '-v7.3');
disp(Ttrain);
disp(Tmeas);

function T = readExistingTable(csvFile)
if exist(csvFile, 'file') == 2
    try
        T = readtable(csvFile, 'TextType', 'string');
    catch
        T = readtable(csvFile);
    end
    T = normalizeTextColumns(T);
else
    T = table();
end
end

function T = normalizeTextColumns(T)
names = {'system', 'category', 'label', 'dictionary', 'noiseType', 'diagnosticStatus'};
for i = 1:numel(names)
    if ismember(names{i}, T.Properties.VariableNames)
        T.(names{i}) = string(T.(names{i}));
    end
end
end

function tf = hasNoiseRow(T, sysName, level, r)
tf = false;
if isempty(T) || ~all(ismember({'system', 'noiseLevel', 'repeat'}, T.Properties.VariableNames))
    return;
end
tf = any(string(T.system) == string(sysName) & ...
    abs(T.noiseLevel - level) < 1e-12 & T.repeat == r);
end

function T = appendRow(T, row)
newRow = struct2table(row, 'AsArray', true);
if isempty(T)
    T = newRow;
else
    T = [T; newRow]; %#ok<AGROW>
end
T = normalizeTextColumns(T);
end
