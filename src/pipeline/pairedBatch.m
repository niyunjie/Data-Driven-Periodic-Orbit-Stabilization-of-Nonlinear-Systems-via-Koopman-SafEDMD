function [summary,trials] = pairedBatch(systems,cfg,pool)
%PAIREDBATCH Preserve catalog order regardless of worker completion order.
stamp = studyStamp(cfg,{'analysis/pairedStudy.m','analysis/compareReturnModels.m', ...
    'analysis/returnJacobian.m'});
folder = fullfile(cfg.rootDir,'output','checkpoints','paired');
pieces = studyBatch(folder,stamp,systems,@(s) pairedStudy(s,cfg),pool);
pieces = [pieces{:}];
summary = vertcat(pieces.summary);
trials = vertcat(pieces.trials);
out = fullfile(cfg.rootDir,'output','comparison');
ensureDir(out);
writetable(summary,fullfile(out,'summary.csv'));
writetable(trials,fullfile(out,'trials.csv'));
end
