function data = pairedStudy(sys,cfg)
%PAIREDSTUDY Compare the eight policies on six independent data splits.
seeds = [41 137 503 701 1009 2027];
sys.nTrainPerControl = 80;
sys.nVal = 120;
sys.nTrials = 40;
sys.nSteps = 12;
[sys.auditJ,sys.auditJhalf] = returnJacobian(sys,cfg);
rows = cell(1,numel(seeds));
raw = rows;
for j = 1:numel(seeds)
    cfg.seed = seeds(j);
    [rows{j},raw{j}] = compareReturnModels(sys,cfg);
    split = "exploratory";
    if j>3, split = "followup"; end
    rows{j}.split = repmat(split,height(rows{j}),1);
    raw{j}.split = repmat(split,height(raw{j}),1);
end
data = struct('summary',vertcat(rows{:}),'trials',vertcat(raw{:}));
assert(height(data.summary)==48 && height(data.trials)==1920,'cycle:IncompletePairing', ...
    'Incomplete comparison for %s.',sys.name);
end
