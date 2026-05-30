function plotSupplementTables(T, outDir, prefix, xVar, yVars, groupVar)
%PLOTSUPPLEMENTTABLES Save compact line plots for supplemental tables.

ensureDir(outDir);
if nargin < 6
    groupVar = '';
end

for i = 1:numel(yVars)
    yVar = yVars{i};
    fig = figure('Visible', 'off', 'Color', 'w');
    hold on;
    if isempty(groupVar)
        Tp = aggregateSeries(T, xVar, yVar, '');
        plot(Tp.x, Tp.y, 'o-', 'LineWidth', 1.4);
    else
        groups = unique(string(T.(groupVar)), 'stable');
        colors = lines(numel(groups));
        for g = 1:numel(groups)
            idx = string(T.(groupVar)) == groups(g);
            Tp = aggregateSeries(T(idx, :), xVar, yVar, '');
            plot(Tp.x, Tp.y, 'o-', 'LineWidth', 1.4, ...
                'Color', colors(g, :), 'DisplayName', char(groups(g)));
        end
        legend('Location', 'best', 'Interpreter', 'none');
    end
    grid on;
    xlabel(xVar, 'Interpreter', 'none');
    ylabel(yVar, 'Interpreter', 'none');
    title([prefix ' ' yVar], 'Interpreter', 'none');
    saveas(fig, fullfile(outDir, [prefix '_' yVar '.png']));
    close(fig);
end
end

function Tp = aggregateSeries(T, xVar, yVar, ~)
x = T.(xVar);
y = T.(yVar);
mask = isfinite(x) & isfinite(y);
x = x(mask);
y = y(mask);
ux = unique(x(:)');
ym = nan(size(ux));
for i = 1:numel(ux)
    ym(i) = mean(y(x == ux(i)), 'omitnan');
end
[xs, order] = sort(ux);
Tp = struct('x', xs, 'y', ym(order));
end
