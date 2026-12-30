function data = sampleDataset(sys, cfg)
%SAMPLEDATASET Collect Poincare return data for zero and unit inputs.

trainXi = [];
trainEta = [];
trainV = [];
trainAttempts = zeros(size(cfg.trainControls));

for c = 1:numel(cfg.trainControls)
    v = cfg.trainControls(c);
    [Xi, Eta, V, trainAttempts(c)] = collectReturns(sys, cfg, sys.nTrainPerControl, sys.trainRadius, ...
        @(n) v * ones(1, n), cfg.seed + 10*c);
    trainXi = [trainXi, Xi]; %#ok<AGROW>
    trainEta = [trainEta, Eta]; %#ok<AGROW>
    trainV = [trainV, V]; %#ok<AGROW>
end

[valXi, valEta, valV, valAttempts] = collectReturns(sys, cfg, sys.nVal, sys.trainRadius, ...
    @(n) (2 * rand(1, n) - 1) * cfg.validationControlMax, cfg.seed + 77);

data = struct();
data.trainXi = trainXi;
data.trainEta = trainEta;
data.trainV = trainV;
data.valXi = valXi;
data.valEta = valEta;
data.valV = valV;
data.trainAttempts = trainAttempts;
data.valAttempts = valAttempts;
end

function [Xi, Eta, V, attempts] = collectReturns(sys, cfg, nWanted, radius, vSampler, seed)
rng(seed,'twister');
Xi = zeros(sys.q, nWanted);
Eta = zeros(sys.q, nWanted);
V = zeros(1, nWanted);
count = 0;
attempts = 0;
maxAttempts = max(50, cfg.maxSampleAttemptsFactor * nWanted);

while count < nWanted && attempts < maxAttempts
    attempts = attempts + 1;
    xi = sampleSectionXi(sys.q, radius, 1);
    v = vSampler(1);
    [eta, ok] = poincareReturn(sys, xi, v, cfg, false);
    if ok && all(isfinite(eta)) && norm(eta) < sys.escapeRadius
        count = count + 1;
        Xi(:, count) = xi;
        Eta(:, count) = eta;
        V(:, count) = v;
    end
end

if count < nWanted
    Xi = Xi(:, 1:count);
    Eta = Eta(:, 1:count);
    V = V(:, 1:count);
    warning('Only collected %d/%d samples for %s.', count, nWanted, sys.name);
end
end
