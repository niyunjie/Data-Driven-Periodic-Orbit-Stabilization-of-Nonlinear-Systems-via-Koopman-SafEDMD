function returns = run_demo()
%RUN_DEMO Learn one controller from scratch and trace eight true returns.
root = fileparts(mfilename('fullpath'));
oldPath = path;
state = rng;
restorePath = onCleanup(@() path(oldPath)); %#ok<NASGU>
restoreRng = onCleanup(@() rng(state)); %#ok<NASGU>
addpath(genpath(fullfile(root,'src')));
cfg = defaultConfig('rich',root);
cfg.seed = 41;
sys = makeSystem('unstable_hopf',cfg);
sys.nTrainPerControl = 80;
sys.nVal = 120;
data = sampleDataset(sys,cfg);
cand = struct('label','poly2','polyDegree',2,'numRbf',0);
dict = buildDictionary(data.trainXi,sys,cand,cfg.seed);
model = fitPoincareSafedmd(data,dict,cfg);
local = struct('A',model.A(1,1),'B0',model.B0(1));
ctrl = designController(local,struct('N',1),sys,cfg);
policy = @(xi) projectedInput(liftData(dict,xi),model,ctrl);
x0 = 0.15;
n = 8;
% The uncontrolled trajectory is continued after leaving the local test
% region for this phase portrait. Benchmark escapes are always failures.
[~,xiOpen,~] = trace(sys,cfg,x0,n,@(~) 0);
[~,xiClosed,v] = trace(sys,cfg,x0,n,policy);
returns = table((0:n)',xiOpen,xiClosed,[v;NaN], ...
    'VariableNames',{'crossing','xiOpen','xiClosed','nextInput'});
out = fullfile(root,'output','demo');
ensureDir(out);
writetable(returns,fullfile(out,'returns.csv'));
drawDemo(sys,cfg,policy,returns,out);
disp(returns);
end

function [X,xi,v] = trace(sys,cfg,x0,n,policy)
xi = nan(n+1,1); xi(1) = x0;
v = nan(n,1);
arcs = cell(n,1);
for k = 1:n
    v(k) = max(-cfg.vClip,min(cfg.vClip,policy(xi(k))));
    [xi(k+1),ok,arc] = poincareReturn(sys,xi(k),v(k),cfg,true);
    assert(ok,'cycle:MissingDemoReturn','Missing return %d.',k);
    arcs{k} = arc.X;
end
X = vertcat(arcs{:});
end

function drawDemo(sys,cfg,policy,T,out)
% Follow the original plotSystemResults phase portrait and convergence plots.
colors = lines(5);
starts = [-0.15 -0.075 0.05 0.10 T.xiClosed(1)];
[~,~,orbit] = poincareReturn(sys,0,0,cfg,true);
fig = figure('Visible','off','Color','w');
plot(orbit.X(:,1),orbit.X(:,2),'k-','LineWidth',2); hold on;
for i = 1:numel(starts)
    [X,xi] = trace(sys,cfg,starts(i),height(T)-1,policy);
    plot(X(:,1),X(:,2),'-','Color',colors(i,:),'LineWidth',1.1);
    plot(sys.p(1)+xi,zeros(size(xi)),'.','Color',colors(i,:),'MarkerSize',12);
end
xlabel('x_1'); ylabel('x_2'); axis equal; grid on;
legend('target orbit','Location','best');
title(sys.label);
saveas(fig,fullfile(out,'phase.png'));
close(fig);

fig = figure('Visible','off','Color','w');
semilogy(T.crossing,abs(T.xiOpen),'--','LineWidth',1.6); hold on;
semilogy(T.crossing,abs(T.xiClosed),'-','LineWidth',1.8);
grid on;
xlabel('Poincare return k'); ylabel('|\xi_k|');
legend('open loop','closed loop','Location','southwest');
title(sys.label);
saveas(fig,fullfile(out,'convergence.png'));
close(fig);
end
