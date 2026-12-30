function sensitivityBatch(results,cfg,pool)
%SENSITIVITYBATCH Refit dictionaries and gains for each training perturbation.
plan = supplementPlan();
stamp = studyStamp(cfg,{'analysis/refitFromData.m','analysis/screenSystem.m', ...
    'analysis/addDatasetNoise.m','analysis/subsampleDataset.m','pipeline/sensitivityBatch.m'});
stamp.plan = plan;
cfg.nSelectTrials = plan.selectionTrials;
cfg.nTheorySamples = plan.theorySamples;
folder = fullfile(cfg.outputRoot,'supplemental');
ensureDir(fullfile(folder,'tables'));
for kind = ["data_sensitivity","training_noise"]
    if kind=="data_sensitivity"
        levels = plan.sampleCounts;
        x = 'actualPerControl';
        metrics = {'closedSuccess','valXiRmse','smallGainMargin','rhoAK'};
    else
        metrics = {'closedSuccess','valXiRmse','smallGainMargin'};
        levels = plan.noiseLevels;
        x = 'noiseLevel';
    end
    names = plan.systems;
    jobs = cell(1,numel(names)*numel(levels)*plan.repeats);
    k = 0;
    for s=1:numel(names)
        base = results{strcmp(cfg.systemNames,names{s})};
        for i=1:numel(levels)
            for r=1:plan.repeats
                k = k+1;
                jobs{k} = struct('name',sprintf('%s_%02d_%d',names{s},i,r), ...
                    'kind',kind,'system',base.system,'data',base.data, ...
                    's',s,'i',i,'r',r,'level',levels(i));
            end
        end
    end
    out = fullfile(cfg.rootDir,'output','checkpoints',char(kind));
    rows = studyBatch(out,stamp,jobs,@(j) refitCase(j,cfg,plan.refitTrials),pool);
    T = struct2table([rows{:}]);
    writetable(T,fullfile(folder,'tables',kind+".csv"));
    plotSupplementTables(T,fullfile(folder,'figures'),char(kind),x,metrics,'system');
end
end

function row = refitCase(job,cfg,nTrials)
s = job.s;
r = job.r;
if job.kind=="data_sensitivity"
    n = job.level;
    data = subsampleDataset(job.data,n,cfg.seed+1000*s+100*n+r);
    seed = cfg.seed+2000*s+100*n+r;
else
    i = job.i;
    data = addDatasetNoise(job.data,job.system,job.level,cfg.seed+3000*s+100*i+r,false);
    seed = cfg.seed+4000*s+100*i+r;
end
fit = refitFromData(job.system,cfg,data,struct('nTrials',nTrials,'seed',seed));
row = fit.summary;
row.repeat = r;
if job.kind=="data_sensitivity"
    row.samplePerControl = n;
    row.actualTrainSamples = size(data.trainXi,2);
    row.actualPerControl = row.actualTrainSamples/numel(cfg.trainControls);
else
    row.noiseLevel = job.level;
    row.noiseType = "training_snapshot";
end
end
