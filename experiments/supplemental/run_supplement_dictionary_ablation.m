%RUN_SUPPLEMENT_DICTIONARY_ABLATION Compare candidate dictionaries saved in rich runs.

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
systems = {'unstable_hopf', 'unstable_hopf_strong', ...
    'unstable_ellipse_skew_shear', 'forced_duffing_hard', ...
    'forced_vdp', 'rossler_upo_c8', 'sprott_a_upo', ...
    'lorenz_upo', 'halvorsen_upo'};

rows = {};
for s = 1:numel(systems)
    sysName = systems{s};
    resultFile = fullfile(richDir, [sysName '_result.mat']);
    fprintf('\n[Dictionary ablation] %s\n', sysName);

    if exist(resultFile, 'file') ~= 2
        warning('Missing result file: %s', resultFile);
        continue;
    end

    S = load(resultFile, 'result');
    selectedLabel = string(S.result.selected.candidate.label);
    candidates = S.result.candidateResults;

    for c = 1:numel(candidates)
        item = candidates{c};
        row = struct();
        row.system = string(sysName);
        row.category = string(S.result.system.category);
        row.dictionary = string(item.candidate.label);
        row.selected = double(string(item.candidate.label) == selectedLabel);
        row.N = item.dict.N;
        row.gainScale = item.gainScale;
        row.score = item.score;
        row.valXiRmse = item.validation.xiRmse;
        row.valLiftRelRmse = item.validation.relativeLiftRmse;
        row.selectionSuccess = item.selection.successRate;
        row.selectionEscape = item.selection.escapeRate;
        row.selectionSaturation = item.selection.saturationRate;
        row.selectionMedianFinal = item.selection.medianFinalNorm;
        row.rhoAK = item.theory.rhoAK;
        row.schur = double(item.theory.isSchur);
        row.screenSmallGainMargin = item.theory.smallGainMargin;
        row.fullSmallGainMargin = NaN;
        if row.selected
            row.fullSmallGainMargin = S.result.summary.smallGainMargin;
        end
        rows{end+1} = row; %#ok<SAGROW>
    end
end

T = struct2table([rows{:}]);
writetable(T, fullfile(tableDir, 'dictionary_ablation.csv'));
save(fullfile(cfg.outputDir, 'dictionary_ablation.mat'), 'T', '-v7.3');

plotDictionaryAblation(T, cfg.figureDir);
disp(T);

function plotDictionaryAblation(T, figDir)
systems = unique(string(T.system), 'stable');
for s = 1:numel(systems)
    idx = string(T.system) == systems(s);
    Ts = sortrows(T(idx, :), 'N');
    x = 1:height(Ts);

    fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 980, 680]);
    tiledlayout(3, 1, 'Padding', 'compact', 'TileSpacing', 'compact');

    nexttile;
    yyaxis left;
    plot(x, Ts.valXiRmse, 'o-', 'LineWidth', 1.3);
    ylabel('validation xi RMSE');
    yyaxis right;
    plot(x, Ts.valLiftRelRmse, 's-', 'LineWidth', 1.3);
    ylabel('lift relative RMSE');
    grid on;
    title([char(systems(s)) ' dictionary validation'], 'Interpreter', 'none');

    nexttile;
    plot(x, Ts.selectionSuccess, 'o-', 'LineWidth', 1.3); hold on;
    plot(x, Ts.selectionEscape, 's-', 'LineWidth', 1.3);
    plot(x, Ts.selectionSaturation, '^-', 'LineWidth', 1.3);
    ylim([-0.05, 1.05]);
    grid on;
    ylabel('rate');
    legend('success', 'escape', 'saturation', 'Location', 'best');

    nexttile;
    yyaxis left;
    plot(x, Ts.rhoAK, 'o-', 'LineWidth', 1.3);
    ylabel('rho(A_K)');
    yyaxis right;
    plot(x, Ts.screenSmallGainMargin, 's-', 'LineWidth', 1.3);
    ylabel('screen small-gain margin');
    grid on;
    xticks(x);
    xticklabels(compose('%s(N=%d)', string(Ts.dictionary), Ts.N));
    xtickangle(30);

    selectedIdx = find(Ts.selected > 0, 1);
    if ~isempty(selectedIdx)
        for ax = findall(fig, 'Type', 'axes')'
            axes(ax); %#ok<LAXES>
            yl = ylim;
            plot([selectedIdx selectedIdx], yl, 'k--', 'LineWidth', 0.8);
            ylim(yl);
        end
    end

    saveas(fig, fullfile(figDir, ['dictionary_ablation_' char(systems(s)) '.png']));
    close(fig);
end
end
