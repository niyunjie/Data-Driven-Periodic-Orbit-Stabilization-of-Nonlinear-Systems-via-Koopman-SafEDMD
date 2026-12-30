function out = subsampleDataset(data, nPerControl, seed)
%SUBSAMPLEDATASET Take an equal-size subset from each training control.

rng(seed,'twister');
controls = unique(data.trainV);
trainXi = [];
trainEta = [];
trainV = [];

for i = 1:numel(controls)
    v = controls(i);
    idx = find(abs(data.trainV - v) < 1e-12);
    if isempty(idx)
        continue;
    end
    n = min(nPerControl, numel(idx));
    pick = idx(randperm(numel(idx), n));
    trainXi = [trainXi, data.trainXi(:, pick)]; %#ok<AGROW>
    trainEta = [trainEta, data.trainEta(:, pick)]; %#ok<AGROW>
    trainV = [trainV, data.trainV(:, pick)]; %#ok<AGROW>
end

out = data;
out.trainXi = trainXi;
out.trainEta = trainEta;
out.trainV = trainV;
end
