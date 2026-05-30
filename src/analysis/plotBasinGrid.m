function plotBasinGrid(basin, sysName, outPath)
%PLOTBASINGRID Plot deterministic attraction/success grid.

fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100, 100, 980, 420]);
tiledlayout(1, 2, 'Padding', 'compact', 'TileSpacing', 'compact');

if basin.q == 1
    nexttile;
    plot(basin.x, double(basin.openSuccess), 'o--', 'LineWidth', 1.2); hold on;
    plot(basin.x, double(basin.closedSuccess), 's-', 'LineWidth', 1.4);
    ylim([-0.05, 1.05]); grid on;
    xlabel('\xi_1'); ylabel('success');
    legend('open loop', 'closed loop', 'Location', 'best');
    title([sysName ' success line'], 'Interpreter', 'none');

    nexttile;
    semilogy(basin.x, basin.openFinal, 'o--', 'LineWidth', 1.2); hold on;
    semilogy(basin.x, basin.closedFinal, 's-', 'LineWidth', 1.4);
    grid on;
    xlabel('\xi_1'); ylabel('final ||\xi||');
    legend('open loop', 'closed loop', 'Location', 'best');
    title([sysName ' final error'], 'Interpreter', 'none');
else
    nexttile;
    imagesc(basin.x, basin.y, double(basin.openSuccess));
    axis xy equal tight;
    colorbar;
    caxis([0 1]);
    xlabel('\xi_1'); ylabel('\xi_2');
    title([sysName ' open-loop success'], 'Interpreter', 'none');

    nexttile;
    imagesc(basin.x, basin.y, double(basin.closedSuccess));
    axis xy equal tight;
    colorbar;
    caxis([0 1]);
    xlabel('\xi_1'); ylabel('\xi_2');
    title([sysName ' closed-loop success'], 'Interpreter', 'none');
end

saveas(fig, outPath);
close(fig);
end
