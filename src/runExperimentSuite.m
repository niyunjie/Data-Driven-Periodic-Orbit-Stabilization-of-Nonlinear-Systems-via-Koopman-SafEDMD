function suite = runExperimentSuite(mode, systemNames)
%RUNEXPERIMENTSUITE Run one or more Poincare-SafEDMD experiments.

if nargin < 1
    mode = 'quick';
end

thisFile = mfilename('fullpath');
rootDir = fileparts(fileparts(thisFile));
cfg = defaultConfig(mode, rootDir);

if nargin >= 2 && ~isempty(systemNames)
    cfg.systemNames = systemNames;
end

rng(cfg.seed);
ensureDir(cfg.outputDir);
ensureDir(cfg.figureDir);
ensureDir(fullfile(cfg.outputDir, 'tables'));

fprintf('Poincare-SafEDMD experiment suite (%s)\n', cfg.mode);
fprintf('Output directory: %s\n\n', cfg.outputDir);

results = cell(numel(cfg.systemNames), 1);
for i = 1:numel(cfg.systemNames)
    sys = makeSystem(cfg.systemNames{i}, cfg);
    fprintf('\n=== [%d/%d] %s ===\n', i, numel(cfg.systemNames), sys.label);
    results{i} = runSingleSystem(sys, cfg);
end

summary = buildSummaryTable(results);
summaryCsv = fullfile(cfg.outputDir, 'results_summary.csv');
writetable(summary, summaryCsv);

matPath = fullfile(cfg.outputDir, 'results.mat');
save(matPath, 'results', 'summary', 'cfg', '-v7.3');

plotSuiteSummary(summary, cfg);

suite = struct();
suite.mode = cfg.mode;
suite.results = results;
suite.summary = summary;
suite.summaryCsv = summaryCsv;
suite.matPath = matPath;
suite.figureDir = cfg.figureDir;

fprintf('\nSaved summary to %s\n', summaryCsv);
fprintf('Saved MAT data to %s\n', matPath);
end
