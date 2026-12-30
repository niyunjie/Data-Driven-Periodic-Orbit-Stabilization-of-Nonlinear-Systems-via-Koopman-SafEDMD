function plotComparison(T,folder)
%PLOTCOMPARISON Use the same MATLAB bars and axes as the screening summary.
fig = figure('Visible','off','Color','w','Position',[50 50 1460 830]);
cleanup = onCleanup(@() close(fig));
layout = tiledlayout(2,2,'TileSpacing','compact','Padding','compact');
categories = unique(T.category,'stable');
for j=1:numel(categories)
    nexttile;
    sub = T(T.category==categories(j),:);
    bars = barh([sub.open sub.joint_linear sub.quadratic sub.tangent_projected],0.88);
    labels = replace(sub.system,["unstable_","forced_","_upo"],"");
    labels = replace(labels,["van_der_pol","vdp","rossler","sprott_a","mu05","mu2","c6","c8","a15"], ...
        ["Van der Pol","Van der Pol","Rössler","Sprott A","mu = 0.5","mu = 2","c = 6","c = 8","a = 0.15"]);
    labels = regexprep(replace(labels,"_"," "),'^([a-z])','${upper($1)}');
    set(gca,'YDir','reverse','YTick',1:height(sub),'YTickLabel',labels, ...
        'TickLabelInterpreter','none','FontSize',10);
    grid on;
    xlim([0 123]);
    xticks(0:20:120);
    titles = ["Unstable cycles","Classical oscillators","Forced responses","Orbits in chaotic systems"];
    title(titles(j));
    for row = find(all(sub{:,3:end}==0,2))'
        text(3,row,'0 / 120 for all eight policies','Color',[0.3 0.3 0.3]);
    end
end
key = legend(bars,'Open loop','Joint linear','Full quadratic lift', ...
    'Tangent + input correction','Orientation','horizontal');
key.Layout.Tile = 'south';
xlabel(layout,'Successful starts out of 120 at return 12');
title(layout,'Follow-up trials on the nonlinear return map');
saveas(fig,fullfile(folder,'followup.png'));
end
