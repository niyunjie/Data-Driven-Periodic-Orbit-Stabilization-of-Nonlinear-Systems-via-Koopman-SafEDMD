function dictionaryReport(results,cfg)
%DICTIONARYREPORT Report every screened candidate, including rejected ones.
tableDir = fullfile(cfg.outputDir,'tables');
rows = cell(1,sum(cellfun(@(base) numel(base.candidateResults),results)));
index = 0;
for s=1:numel(results)
    base = results{s};
    sysName = base.system.name;
    selectedLabel = string(base.selected.candidate.label);
    candidates = base.candidateResults;

    for c = 1:numel(candidates)
        item = candidates{c};
        row = struct();
        row.system = string(sysName);
        row.category = string(base.system.category);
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
            row.fullSmallGainMargin = base.summary.smallGainMargin;
        end
        index = index+1;
        rows{index} = row;
    end
end

T = struct2table([rows{:}]);
writetable(T, fullfile(tableDir, 'dictionary_ablation.csv'));
save(fullfile(cfg.outputDir, 'dictionary_ablation.mat'), 'T', '-v7.3');

plotDictionaryAblation(T, cfg.figureDir);
end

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
