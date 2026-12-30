function [summary, trials] = run_comparison()
%RUN_COMPARISON Refit all methods on matched data. No saved MAT files needed.
root = fileparts(mfilename('fullpath'));
state = rng;
oldPath = path;
restoreRng = onCleanup(@() rng(state)); %#ok<NASGU>
restorePath = onCleanup(@() path(oldPath)); %#ok<NASGU>
addpath(genpath(fullfile(root,'src')));
cfg = defaultConfig('rich',root);
out = fullfile(root,'output','comparison');
ensureDir(out);
names = {'unstable_hopf','unstable_ellipse_skew_shear','rossler_upo', ...
         'halvorsen_upo','forced_vdp'};
% The first three splits informed the tangent feedback design. Reserve three
% additional splits to check it without selecting on their performance.
seeds = [41 137 503 701 1009 2027];
rows = cell(numel(names),numel(seeds));
raw = cell(size(rows));
for i = 1:numel(names)
    sys = makeSystem(names{i},cfg);
    sys.nTrainPerControl = 80;
    sys.nVal = 120;
    sys.nTrials = 40;
    sys.nSteps = 12;
    [sys.auditJ,sys.auditJhalf] = returnJacobian(sys,cfg);
    for j = 1:numel(seeds)
        cfg.seed = seeds(j);
        fprintf('Paired comparison | %s | seed %d\n',sys.name,cfg.seed);
        [rows{i,j},raw{i,j}] = compareReturnModels(sys,cfg);
        split = "exploratory";
        if j>3, split = "followup"; end
        rows{i,j}.split = repmat(split,height(rows{i,j}),1);
        raw{i,j}.split = repmat(split,height(raw{i,j}),1);
    end
end
summary = vertcat(rows{:});
trials = vertcat(raw{:});
writetable(summary,fullfile(out,'summary.csv'));
writetable(trials,fullfile(out,'trials.csv'));
fprintf('Wrote %d rows and %d paired trial records to %s\n', ...
    height(summary), height(trials), out);
end
