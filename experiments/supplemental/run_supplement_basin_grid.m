%RUN_SUPPLEMENT_BASIN_GRID Deterministic basin-of-attraction scans.

clc;
rootDir = fileparts(fileparts(fileparts(mfilename('fullpath'))));
addpath(genpath(fullfile(rootDir, 'src')));

cfg = defaultConfig('rich', rootDir);
cfg.outputDir = fullfile(cfg.outputRoot, 'supplemental');
cfg.figureDir = fullfile(cfg.outputDir, 'figures');
ensureDir(cfg.outputDir);
ensureDir(cfg.figureDir);
tableDir = fullfile(cfg.outputDir, 'tables');
ensureDir(tableDir);

richDir = fullfile(cfg.outputRoot, 'rich');

items = {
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

rows = {};
for i = 1:size(items, 1)
    sysName = items{i, 1};
    gridN = items{i, 2};
    radiusScale = items{i, 3};
    resultFile = fullfile(richDir, [sysName '_result.mat']);
    fprintf('\n[Basin grid] %s, gridN=%d, radiusScale=%.2f\n', sysName, gridN, radiusScale);

    if exist(resultFile, 'file') ~= 2
        warning('Missing result file: %s', resultFile);
        continue;
    end

    S = load(resultFile, 'result');
    basin = runBasinGrid(S.result, cfg, gridN, radiusScale, cfg.seed + 17000 + i);
    save(fullfile(cfg.outputDir, ['basin_grid_' sysName '.mat']), 'basin', 'sysName', 'gridN', 'radiusScale', '-v7.3');
    plotBasinGrid(basin, sysName, fullfile(cfg.figureDir, ['basin_grid_' sysName '.png']));

    row = struct();
    row.system = string(sysName);
    row.category = string(S.result.system.category);
    row.q = S.result.system.q;
    row.gridN = gridN;
    row.radius = basin.radius;
    row.radiusScale = radiusScale;
    row.closedGridSuccess = mean(basin.closedSuccess(:));
    row.openGridSuccess = mean(basin.openSuccess(:));
    row.closedGridEscape = mean(basin.closedEscape(:));
    row.openGridEscape = mean(basin.openEscape(:));
    row.closedMedianFinal = median(basin.closedFinal(isfinite(basin.closedFinal)), 'omitnan');
    row.openMedianFinal = median(basin.openFinal(isfinite(basin.openFinal)), 'omitnan');
    row.richClosedSuccess = S.result.summary.closedSuccess;
    row.richOpenSuccess = S.result.summary.openSuccess;
    row.theorySmallGainMargin = S.result.summary.smallGainMargin;
    row.theoryRhoAK = S.result.summary.rhoAK;
    rows{end+1} = row; %#ok<SAGROW>

    fprintf('  closed grid success %.2f, open grid success %.2f\n', ...
        row.closedGridSuccess, row.openGridSuccess);
end

T = struct2table([rows{:}]);
writetable(T, fullfile(tableDir, 'basin_grid_summary.csv'));
save(fullfile(cfg.outputDir, 'basin_grid_summary.mat'), 'T', '-v7.3');
disp(T);
