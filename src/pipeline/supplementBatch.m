function supplementBatch(results,cfg,pool)
%SUPPLEMENTBATCH Re-evaluate the selected controllers on the original panels.
plan = supplementPlan();
cfg.outputDir = fullfile(cfg.outputRoot,'supplemental');
cfg.figureDir = fullfile(cfg.outputDir,'figures');
folder = fullfile(cfg.outputDir,'tables');
ensureDir(folder);
ensureDir(cfg.figureDir);
dictionaryReport(results,cfg);
stamp = studyStamp(cfg,{'analysis/refitFromData.m','analysis/screenSystem.m', ...
    'analysis/basinGrid.m','analysis/simulateClosedLoopMeasurementNoise.m', ...
    'pipeline/supplementBatch.m'});
stamp.plan = plan;
out = fullfile(cfg.rootDir,'output','checkpoints');
grids = plan.grids;
jobs = cell(1,size(grids,1));
for s=1:numel(jobs)
    base = results{strcmp(cfg.systemNames,grids{s,1})};
    jobs{s} = struct('name',base.system.name,'base',base,'gridN',grids{s,2}, ...
        'radiusScale',grids{s,3},'seed',cfg.seed+17000+s);
end
basins = studyBatch(fullfile(out,'basin'),stamp,jobs,@(j) basinCase(j,cfg),pool);
rows = cell(size(basins));
for s=1:numel(basins)
    name = jobs{s}.name;
    plotBasinGrid(basins{s}.grid,name,fullfile(cfg.figureDir,['basin_grid_' name '.png']));
    rows{s} = basins{s}.row;
end
writetable(struct2table([rows{:}]),fullfile(folder,'basin_grid_summary.csv'));

for kind = ["control_saturation","feedback_measurement_noise"]
    if kind=="control_saturation"
        names = plan.saturation;
        levels = plan.vClips;
        x = 'vClip';
    else
        names = plan.systems;
        levels = plan.noiseLevels;
        x = 'noiseLevel';
    end
    jobs = cell(1,numel(names)*numel(levels));
    for s=1:numel(names)
        base = results{strcmp(cfg.systemNames,names{s})};
        for i=1:numel(levels)
            jobs{(s-1)*numel(levels)+i} = struct('name',sprintf('%s_%02d',names{s},i), ...
                'kind',kind,'base',base,'s',s,'i',i,'level',levels(i));
        end
    end
    values = studyBatch(fullfile(out,char(kind)),stamp,jobs,@(j) evaluateCase(j,cfg,plan),pool);
    T = struct2table([values{:}]);
    writetable(T,fullfile(folder,kind+".csv"));
    plotSupplementTables(T,cfg.figureDir,char(kind),x, ...
        {'closedSuccess','closedMedianFinal','saturation'},'system');
end
end

function value = basinCase(job,cfg)
base = job.base;
basin = basinGrid(base,cfg,job.gridN,job.radiusScale,job.seed);
row = struct();
row.system = string(base.system.name);
row.category = string(base.system.category);
row.q = base.system.q;
row.gridN = job.gridN;
row.radius = basin.radius;
row.radiusScale = job.radiusScale;
row.closedGridSuccess = mean(basin.closedSuccess(:));
row.openGridSuccess = mean(basin.openSuccess(:));
row.closedGridEscape = mean(basin.closedEscape(:));
row.openGridEscape = mean(basin.openEscape(:));
row.closedMedianFinal = median(basin.closedFinal(isfinite(basin.closedFinal)), 'omitnan');
row.openMedianFinal = median(basin.openFinal(isfinite(basin.openFinal)), 'omitnan');
row.richClosedSuccess = base.summary.closedSuccess;
row.richOpenSuccess = base.summary.openSuccess;
row.theorySmallGainMargin = base.summary.smallGainMargin;
row.theoryRhoAK = base.summary.rhoAK;
value = struct('grid',basin,'row',row);
end

function row = evaluateCase(job,cfg,plan)
base = job.base;
sys = base.system;
best = base.selected;
row = base.summary;
if job.kind=="control_saturation"
    cfg.vClip = job.level;
    sim = simulateClosedLoop(sys,best.dict,best.model,best.K,cfg,plan.clipTrials,sys.nSteps, ...
        sys.testRadius,cfg.seed+6100*job.s,false);
    row.vClip = cfg.vClip;
    if row.maxInputBound>cfg.vClip
        row.diagnosticStatus = "input_bound_exceeded";
        row.smallGainMargin = NaN;
    end
else
    sim = simulateClosedLoopMeasurementNoise(sys,best.dict,best.model,best.K,cfg, ...
        plan.feedbackTrials,sys.nSteps,sys.testRadius,cfg.seed+5000*job.s+job.i,job.level);
    row.noiseLevel = job.level;
    row.repeat = 0;
    row.noiseType = "feedback_measurement";
    if job.level>0
        row.diagnosticStatus = "not_evaluated_with_noise";
        row.smallGainMargin = NaN;
    end
end
row.closedSuccess = sim.successRate;
row.closedEscape = sim.escapeRate;
row.closedMedianFinal = sim.medianFinalNorm;
row.saturation = sim.saturationRate;
end
