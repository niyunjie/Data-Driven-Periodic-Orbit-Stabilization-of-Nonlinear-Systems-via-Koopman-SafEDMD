function summary = rebuildOutputSummary(mode, rootDir)
%REBUILDOUTPUTSUMMARY Rebuild global summary from per-system result MAT files.

if nargin < 1
    mode = 'rich';
end
if nargin < 2
    rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
end

outDir = fullfile(rootDir, 'output', mode);
files = dir(fullfile(outDir, '*_result.mat'));
rows = {};
results = {};

for i = 1:numel(files)
    S = load(fullfile(files(i).folder, files(i).name), 'result');
    if isfield(S, 'result') && isfield(S.result, 'summary')
        rows{end+1} = S.result.summary; %#ok<AGROW>
        results{end+1} = S.result; %#ok<AGROW>
    end
end

if isempty(rows)
    summary = table();
    warning('No result files found in %s.', outDir);
    return;
end

summary = struct2table([rows{:}]);
summary = sortrows(summary, {'category', 'system'});
writetable(summary, fullfile(outDir, 'results_summary_all.csv'));
save(fullfile(outDir, 'results_all.mat'), 'summary', 'results', '-v7.3');

cfg = defaultConfig(mode, rootDir);
plotSuiteSummary(summary, cfg);
writeCombinedRadiusSweeps(results, outDir);
end

function writeCombinedRadiusSweeps(results, outDir)
tables = {};
for i = 1:numel(results)
    if ~isfield(results{i}, 'radiusSweep')
        continue;
    end
    s = results{i}.radiusSweep;
    sys = results{i}.system;
    T = table( ...
        repmat(string(sys.name), numel(s.radii), 1), ...
        repmat(string(sys.category), numel(s.radii), 1), ...
        s.scales(:), s.radii(:), ...
        s.openSuccess(:), s.closedSuccess(:), ...
        s.openEscape(:), s.closedEscape(:), ...
        s.openMedianFinal(:), s.closedMedianFinal(:), ...
        'VariableNames', {'system', 'category', 'radiusScale', 'radius', ...
        'openSuccess', 'closedSuccess', 'openEscape', 'closedEscape', ...
        'openMedianFinal', 'closedMedianFinal'});
    tables{end+1} = T; %#ok<AGROW>
end

if ~isempty(tables)
    Tall = vertcat(tables{:});
    writetable(Tall, fullfile(outDir, 'tables', 'radius_sweep_all.csv'));
end
end
