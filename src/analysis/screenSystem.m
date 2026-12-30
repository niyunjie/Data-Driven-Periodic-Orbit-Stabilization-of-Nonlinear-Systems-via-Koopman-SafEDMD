function result = screenSystem(sys,cfg)
%SCREENSYSTEM Screen gains on selection starts and evaluate on fresh starts.
data = sampleDataset(sys,cfg);
assert(numel(data.trainV)==numel(cfg.trainControls)*sys.nTrainPerControl && ...
    numel(data.valV)==sys.nVal,'cycle:InsufficientData','Incomplete samples for %s.',sys.name);
opts = struct('nTrials',sys.nTrials,'seed',cfg.seed+301,'keepExample',true);
result = refitFromData(sys,cfg,data,opts);
assert(isequal(result.openLoop.firstXi,result.closedLoop.firstXi), ...
    'cycle:Pairing','Screening starts differ for %s.',sys.name);
best = result.selected;
result.radiusSweep = radiusSweep(sys,best.dict,best.model,best.K,cfg);
end
