function screenFigures(results,changed,cfg)
%SCREENFIGURES Keep plotting on the client and restore missing plots on resume.
ensureDir(cfg.figureDir);
suffixes = ["original","convergence","control","phase","radius_sweep","dictionary"];
renderer = which('plotSystemResults');
for i=1:numel(results)
    sys = results{i}.system;
    files = fullfile(cfg.figureDir,sys.category,string(sys.name)+"_"+suffixes+".png");
    mark = fullfile(cfg.outputDir,[sys.name '_result.mat']);
    key = fullfile(cfg.rootDir,'output','checkpoints',cfg.mode,[sys.name '.mat']);
    if ~ismember(i,changed) && isfile(mark) && all(isfile(files))
        cache = dir(mark);
        sources = [dir(renderer);dir(key)];
        if all(cache.datenum >= [sources.datenum]), continue; end
    end
    fprintf('Plotting %s | %d/%d | %s\n',cfg.mode,i,numel(results),sys.name);
    plotSystemResults(results{i},cfg);
    assert(all(isfile(files)),'cycle:MissingPlot','Incomplete figures for %s.',sys.name);
    result = results{i};
    save(mark,'result','-v7');
end
if numel(results)==numel(cfg.systemNames)
    plotSuiteSummary(buildSummaryTable(results),cfg);
end
end
