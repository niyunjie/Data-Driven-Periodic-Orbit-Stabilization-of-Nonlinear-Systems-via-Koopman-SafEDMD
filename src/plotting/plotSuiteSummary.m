function plotSuiteSummary(summary, cfg)
%PLOTSUITESUMMARY Save cross-system success-rate comparison.

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 1280, 560]);
x = 1:height(summary);
bar(x - 0.18, summary.openSuccess, 0.35); hold on;
bar(x + 0.18, summary.closedSuccess, 0.35);
set(gca, 'XTick', x, 'XTickLabel', summary.system);
set(gca, 'TickLabelInterpreter', 'none');
xtickangle(45);
ylim([0, 1.05]);
ylabel('success rate');
legend('open loop', 'closed loop', 'Location', 'best');
grid on;
title('Poincare return stabilization success');
saveas(fig, fullfile(cfg.figureDir, 'summary_success.png'));
close(fig);

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 900, 520]);
cats = unique(summary.category, 'stable');
meansOpen = zeros(size(cats));
meansClosed = zeros(size(cats));
for i = 1:numel(cats)
    idx = summary.category == cats(i);
    meansOpen(i) = mean(summary.openSuccess(idx));
    meansClosed(i) = mean(summary.closedSuccess(idx));
end
x = 1:numel(cats);
bar(x - 0.18, meansOpen, 0.35); hold on;
bar(x + 0.18, meansClosed, 0.35);
catLabels = strrep(cellstr(cats), '_', ' ');
set(gca, 'XTick', x, 'XTickLabel', catLabels);
set(gca, 'TickLabelInterpreter', 'none');
xtickangle(20);
ylim([0, 1.05]);
ylabel('mean success rate');
legend('open loop', 'closed loop', 'Location', 'best');
grid on;
title('Category-level stabilization success');
saveas(fig, fullfile(cfg.figureDir, 'summary_success_by_category.png'));
close(fig);
end
