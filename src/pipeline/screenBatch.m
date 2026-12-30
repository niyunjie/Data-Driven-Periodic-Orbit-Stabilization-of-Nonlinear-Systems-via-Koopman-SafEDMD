function [results,changed] = screenBatch(systems,cfg,pool)
%SCREENBATCH Checkpoint the numerical work separately from figure rendering.
stamp = studyStamp(cfg,{'analysis/screenSystem.m','analysis/refitFromData.m'});
folder = fullfile(cfg.rootDir,'output','checkpoints',cfg.mode);
[results,changed] = studyBatch(folder,stamp,systems,@(s) screenSystem(s,cfg),pool);
summary = buildSummaryTable(results);
assert(isequal(cellstr(summary.system(:))',cfg.systemNames),'cycle:MissingSystem', ...
    'Incomplete %s screening.',cfg.mode);
ensureDir(cfg.outputDir);
writetable(summary,fullfile(cfg.outputDir,'results_summary.csv'));
folder = fullfile(cfg.outputDir,'tables');
ensureDir(folder);
tables = cell(size(results));
for k=1:numel(results)
    sys = results{k}.system;
    T = radiusTable(results{k});
    writetable(T,fullfile(folder,[sys.name '_radius_sweep.csv']));
    category = repmat(string(sys.category),height(T),1);
    tables{k} = addvars(T,category,'After','system');
end
writetable(vertcat(tables{:}),fullfile(folder,'radius_sweep_all.csv'));
end

function T = radiusTable(result)
s = result.radiusSweep;
T = table( ...
    repmat(string(result.system.name), numel(s.radii), 1), ...
    s.scales(:), s.radii(:), ...
    s.openSuccess(:), s.closedSuccess(:), ...
    s.openEscape(:), s.closedEscape(:), ...
    s.openMedianFinal(:), s.closedMedianFinal(:), ...
    'VariableNames', {'system', 'radiusScale', 'radius', ...
    'openSuccess', 'closedSuccess', 'openEscape', 'closedEscape', ...
    'openMedianFinal', 'closedMedianFinal'});
end
