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
sampleCounts = [20, 40, 80, 160, 320, 640];
nRepeats = 4;
csvFile = fullfile(tableDir, 'data_sensitivity.csv');
matFile = fullfile(cfg.outputDir, 'data_sensitivity.mat');
T = readExistingTable(csvFile);

for s = 1:numel(systems)
    S = load(fullfile(cfg.outputRoot, 'rich', [systems{s} '_result.mat']), 'result');
    base = S.result;
    sys = base.system;
    fprintf('\nData sensitivity: %s\n', sys.name);
    for n = sampleCounts
        for r = 1:nRepeats
            if hasRow(T, sys.name, n, r)
                fprintf('  n=%d rep=%d already done, skipping.\n', n, r);
                continue;
            end
            dataSub = subsampleDataset(base.data, n, cfg.seed + 1000*s + 100*n + r);
            opts = struct('nTrials', 45, 'nSteps', sys.nSteps, ...
                'radius', sys.testRadius, 'seed', cfg.seed + 2000*s + 100*n + r, ...
                'estimateResidual', true);
            fit = refitFromData(sys, cfg, dataSub, opts);
            row = fit.summary;
            row.samplePerControl = n;
            row.repeat = r;
            row.actualTrainSamples = size(dataSub.trainXi, 2);
            row.actualPerControl = row.actualTrainSamples / numel(cfg.trainControls);
            T = appendRow(T, row);
            writetable(T, csvFile);
            save(matFile, 'T', 'systems', 'sampleCounts', 'nRepeats', '-v7.3');
            fprintf('  n=%d rep=%d closed=%.2f margin=%.3g rmse=%.3g\n', ...
                n, r, row.closedSuccess, row.smallGainMargin, row.valXiRmse);
        end
    end
end

plotSupplementTables(T, cfg.figureDir, 'data_sensitivity', 'actualPerControl', ...
    {'closedSuccess', 'valXiRmse', 'smallGainMargin', 'rhoAK'}, 'system');
save(matFile, 'T', 'systems', 'sampleCounts', 'nRepeats', '-v7.3');
disp(T);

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
names = {'system', 'category', 'label', 'dictionary', 'diagnosticStatus'};
for i = 1:numel(names)
    if ismember(names{i}, T.Properties.VariableNames)
        T.(names{i}) = string(T.(names{i}));
    end
end
end

function tf = hasRow(T, sysName, n, r)
tf = false;
if isempty(T) || ~all(ismember({'system', 'samplePerControl', 'repeat'}, T.Properties.VariableNames))
    return;
end
tf = any(string(T.system) == string(sysName) & ...
    T.samplePerControl == n & T.repeat == r);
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
