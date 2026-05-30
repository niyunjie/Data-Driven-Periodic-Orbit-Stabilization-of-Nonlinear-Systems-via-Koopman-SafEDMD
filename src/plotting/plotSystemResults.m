function plotSystemResults(result, cfg)
%PLOTSYSTEMRESULTS Save convergence, control, and trajectory/section plots.

sys = result.system;
categoryDir = fullfile(cfg.figureDir, sys.category);
ensureDir(categoryDir);
figPrefix = fullfile(categoryDir, sys.name);

plotOriginalSystem(result, cfg, [figPrefix '_original.png']);
plotConvergence(result, [figPrefix '_convergence.png']);
plotControl(result, [figPrefix '_control.png']);
plotPhaseOrSection(result, cfg, [figPrefix '_phase.png']);
plotRadiusSweep(result, [figPrefix '_radius_sweep.png']);
plotDictionaryComparison(result, [figPrefix '_dictionary.png']);
end

function plotConvergence(result, outPath)
closed = result.closedLoop.norms;
open = result.openLoop.norms;
k = 0:size(closed, 1)-1;

fig = figure('Visible', 'off', 'Color', 'w');
semilogy(k, robustMedian(open, 2), '--', 'LineWidth', 1.6); hold on;
semilogy(k, robustMedian(closed, 2), '-', 'LineWidth', 1.8);
grid on;
xlabel('Poincare return k');
ylabel('median ||\xi_k||');
legend('open loop', 'closed loop', 'Location', 'southwest');
title(strrep(result.system.label, '_', '\_'));
saveas(fig, outPath);
close(fig);
end

function plotOriginalSystem(result, cfg, outPath)
sys = result.system;
fig = figure('Visible', 'off', 'Color', 'w');

if strcmpi(sys.category, 'chaotic_upo')
    plotChaoticOriginal(sys, cfg);
elseif sys.n == 2
    [~, targetX] = oneReturnTrajectory(sys, zeros(sys.q, 1), 0, cfg);
    plot(targetX(:, 1), targetX(:, 2), 'k-', 'LineWidth', 2.0); hold on;

    lim = max(1.2, max(abs(targetX(:))) + 0.55);
    [X1, X2] = meshgrid(linspace(-lim, lim, 17), linspace(-lim, lim, 17));
    U = zeros(size(X1));
    V = zeros(size(X2));
    for i = 1:numel(X1)
        dx = sys.ode(0, [X1(i); X2(i)], 0);
        nrm = max(norm(dx), 1e-8);
        U(i) = dx(1) / nrm;
        V(i) = dx(2) / nrm;
    end
    quiver(X1, X2, U, V, 0.35, 'Color', [0.70, 0.70, 0.70]);

    colors = lines(5);
    for j = 1:5
        xi0 = sampleSectionXi(sys.q, min(sys.trainRadius * 1.2, sys.escapeRadius * 0.8), 1);
        [Xall, ~] = openLoopContinuousTrajectory(sys, cfg, xi0, min(sys.nSteps, 8));
        if ~isempty(Xall)
            plot(Xall(:, 1), Xall(:, 2), '-', 'Color', colors(j, :), 'LineWidth', 1.0);
        end
    end
    plot(sys.p(1), sys.p(2), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    xlabel('x_1');
    ylabel('x_2');
    axis equal;
    xlim([-lim, lim]);
    ylim([-lim, lim]);
    grid on;
    legend('target periodic orbit', 'normalized vector field', 'Location', 'best');
else
    [T, X] = oneReturnTrajectory(sys, zeros(sys.q, 1), 0, cfg);
    if isempty(T)
        T = linspace(0, sys.period, size(X, 1));
    end
    plot(T, X(:, 1), 'LineWidth', 1.5); hold on;
    plot(T, X(:, 2), 'LineWidth', 1.5);
    xlabel('time over one forcing period');
    ylabel('state');
    legend('x_1', 'x_2', 'Location', 'best');
    grid on;
end

title([strrep(sys.label, '_', '\_') ' open-loop geometry']);
saveas(fig, outPath);
close(fig);
end

function plotControl(result, outPath)
U = result.closedLoop.controls;
fig = figure('Visible', 'off', 'Color', 'w');
plot(1:size(U, 1), robustMedian(U, 2), 'LineWidth', 1.6); hold on;
plot(1:size(U, 1), robustPercentile(U, 25, 2), ':', 'LineWidth', 1.0);
plot(1:size(U, 1), robustPercentile(U, 75, 2), ':', 'LineWidth', 1.0);
grid on;
xlabel('Poincare return k');
ylabel('normalized control v_k');
title([strrep(result.system.label, '_', '\_') ' control']);
saveas(fig, outPath);
close(fig);
end

function plotPhaseOrSection(result, cfg, outPath)
sys = result.system;
fig = figure('Visible', 'off', 'Color', 'w');

if strcmpi(sys.category, 'chaotic_upo')
    [~, targetX] = oneReturnTrajectory(sys, zeros(sys.q, 1), 0, cfg);
    plot3(targetX(:, 1), targetX(:, 2), targetX(:, 3), 'k-', 'LineWidth', 1.8); hold on;
    colors = lines(4);
    for j = 1:4
        xi0 = sampleSectionXi(sys.q, sys.testRadius, 1);
        [Xall, ~] = closedLoopContinuousTrajectory(sys, result.selected.dict, ...
            result.selected.K, cfg, xi0, min(sys.nSteps, 8));
        if ~isempty(Xall)
            plot3(Xall(:, 1), Xall(:, 2), Xall(:, 3), '-', ...
                'Color', colors(j, :), 'LineWidth', 1.0);
        end
    end
    plot3(sys.p(1), sys.p(2), sys.p(3), 'ko', 'MarkerFaceColor', 'k', 'MarkerSize', 5);
    xlabel('x_1');
    ylabel('x_2');
    zlabel('x_3');
    grid on;
    view(35, 22);
    legend('target UPO', 'Location', 'best');
elseif sys.n == 2
    [~, targetX] = oneReturnTrajectory(sys, zeros(sys.q, 1), 0, cfg);
    plot(targetX(:, 1), targetX(:, 2), 'k-', 'LineWidth', 1.8); hold on;
    colors = lines(4);
    for j = 1:4
        xi0 = sampleSectionXi(sys.q, sys.testRadius, 1);
        [Xall, cross] = closedLoopContinuousTrajectory(sys, result.selected.dict, ...
            result.selected.K, cfg, xi0, min(sys.nSteps, 10));
        plot(Xall(:, 1), Xall(:, 2), '-', 'Color', colors(j, :), 'LineWidth', 1.1);
        plot(cross(1, :), cross(2, :), '.', 'Color', colors(j, :), 'MarkerSize', 12);
    end
    xlabel('x_1');
    ylabel('x_2');
    legend('target orbit', 'Location', 'best');
    axis equal;
    grid on;
else
    ex = result.closedLoop.exampleXi;
    if isempty(ex)
        ex = zeros(sys.q, 1);
    end
    pts = sys.p(1:2) + ex(1:2, :);
    plot(sys.p(1), sys.p(2), 'kp', 'MarkerSize', 12, 'MarkerFaceColor', 'k'); hold on;
    plot(pts(1, :), pts(2, :), 'o-', 'LineWidth', 1.3, 'MarkerSize', 4);
    xlabel('x_1 at phase section');
    ylabel('x_2 at phase section');
    legend('target fixed point', 'closed-loop returns', 'Location', 'best');
    grid on;
    axis equal;
end

title(strrep(sys.label, '_', '\_'));
saveas(fig, outPath);
close(fig);
end

function plotRadiusSweep(result, outPath)
s = result.radiusSweep;
fig = figure('Visible', 'off', 'Color', 'w');
plot(s.radii, s.openSuccess, 'o--', 'LineWidth', 1.4); hold on;
plot(s.radii, s.closedSuccess, 's-', 'LineWidth', 1.6);
ylim([-0.02, 1.05]);
grid on;
xlabel('initial section radius');
ylabel('success rate');
legend('open loop', 'closed loop', 'Location', 'southwest');
title([strrep(result.system.label, '_', '\_') ' radius sweep']);
saveas(fig, outPath);
close(fig);
end

function plotDictionaryComparison(result, outPath)
n = numel(result.candidateResults);
labels = strings(1, n);
rmse = nan(1, n);
succ = nan(1, n);
rho = nan(1, n);
schur = nan(1, n);
for i = 1:n
    c = result.candidateResults{i};
    labels(i) = string(c.candidate.label);
    rmse(i) = c.validation.xiRmse;
    succ(i) = c.selection.successRate;
    rho(i) = c.theory.rhoAK;
    schur(i) = double(c.theory.isSchur);
end

fig = figure('Visible', 'off', 'Color', 'w');
tiledlayout(2, 1, 'Padding', 'compact', 'TileSpacing', 'compact');
nexttile;
bar(rmse);
set(gca, 'XTick', 1:n, 'XTickLabel', labels);
xtickangle(25);
ylabel('validation RMSE');
grid on;
nexttile;
yyaxis left;
bar(succ, 0.55);
ylabel('screen success');
ylim([0, 1.05]);
yyaxis right;
plot(1:n, rho, 'ko-', 'LineWidth', 1.2); hold on;
plot(1:n, schur, 'g*', 'MarkerSize', 7);
ylabel('rho(A_K)');
set(gca, 'XTick', 1:n, 'XTickLabel', labels);
xtickangle(25);
grid on;
title(strrep(result.system.label, '_', '\_'));
saveas(fig, outPath);
close(fig);
end

function [T, X] = oneReturnTrajectory(sys, xi, v, cfg)
[~, ok, traj] = poincareReturn(sys, xi, v, cfg, true);
if ok && ~isempty(traj)
    T = traj.T;
    X = traj.X;
else
    T = [];
    X = [];
end
end

function plotChaoticOriginal(sys, cfg)
opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol);
x0 = sys.chaosInit(:);
[~, Xtrans] = ode45(@(t, x) sys.ode(t, x, 0), [0, 25], x0, opts);
xStart = Xtrans(end, :)';
[~, Xattr] = ode45(@(t, x) sys.ode(t, x, 0), linspace(0, 80, 6000), xStart, opts);
[~, targetX] = oneReturnTrajectory(sys, zeros(sys.q, 1), 0, cfg);

plot3(Xattr(:, 1), Xattr(:, 2), Xattr(:, 3), '-', 'Color', [0.70, 0.78, 0.88], 'LineWidth', 0.5); hold on;
plot3(targetX(:, 1), targetX(:, 2), targetX(:, 3), 'k-', 'LineWidth', 1.8);
plot3(sys.p(1), sys.p(2), sys.p(3), 'ro', 'MarkerFaceColor', 'r', 'MarkerSize', 5);
xlabel('x_1');
ylabel('x_2');
zlabel('x_3');
grid on;
view(35, 22);
legend('chaotic attractor trajectory', 'selected UPO', 'Poincare point', 'Location', 'best');
end

function [Xall, crossings] = closedLoopContinuousTrajectory(sys, dict, K, cfg, xi0, nSteps)
xi = xi0;
Xall = [];
crossings = zeros(sys.n, nSteps + 1);
crossings(:, 1) = sys.xiToState(xi);

for k = 1:nSteps
    z = liftData(dict, xi);
    v = K * z;
    v = max(min(v, cfg.vClip), -cfg.vClip);
    [eta, ok, traj] = poincareReturn(sys, xi, v, cfg, true);
    if ~ok || isempty(traj)
        crossings = crossings(:, 1:k);
        break;
    end
    Xall = [Xall; traj.X]; %#ok<AGROW>
    xi = eta;
    crossings(:, k+1) = sys.xiToState(xi);
end
end

function [Xall, crossings] = openLoopContinuousTrajectory(sys, cfg, xi0, nSteps)
xi = xi0;
Xall = [];
crossings = zeros(sys.n, nSteps + 1);
crossings(:, 1) = sys.xiToState(xi);

for k = 1:nSteps
    [eta, ok, traj] = poincareReturn(sys, xi, 0, cfg, true);
    if ~ok || isempty(traj)
        crossings = crossings(:, 1:k);
        break;
    end
    Xall = [Xall; traj.X]; %#ok<AGROW>
    xi = eta;
    crossings(:, k+1) = sys.xiToState(xi);
end
end
