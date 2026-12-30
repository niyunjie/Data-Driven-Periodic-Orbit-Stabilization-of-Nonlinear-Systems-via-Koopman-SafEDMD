function sim = simulateClosedLoopMeasurementNoise(sys, dict, model, K, cfg, nTrials, nSteps, radius, seed, noiseLevel)
%SIMULATECLOSEDLOOPMEASUREMENTNOISE Controller sees noisy section coordinates.

rng(seed,'twister');
norms = nan(nSteps + 1, nTrials);
controls = nan(nSteps, nTrials);
saturated = false(nSteps, nTrials);
escaped = false(1, nTrials);
success = false(1, nTrials);
sigma = noiseLevel * max(radius, eps);

for j = 1:nTrials
    xi = sampleSectionXi(sys.q, radius, 1);
    norms(1, j) = norm(xi);
    for k = 1:nSteps
        xiMeas = xi + sigma * randn(size(xi));
        z = liftData(dict, xiMeas);
        vRaw = K * z;
        v = max(min(vRaw, cfg.vClip), -cfg.vClip);
        controls(k, j) = v;
        saturated(k, j) = abs(v - vRaw) > 1e-10;
        [eta, ok] = poincareReturn(sys, xi, v, cfg, false);
        if ~ok || norm(eta) > sys.escapeRadius || any(~isfinite(eta))
            escaped(j) = true;
            norms(k+1:end, j) = NaN;
            break;
        end
        xi = eta;
        norms(k+1, j) = norm(xi);
    end
    if ~escaped(j) && norms(end, j) < sys.successTol
        success(j) = true;
    end
end

finalNorms = norms(end, :);
validFinal = finalNorms(isfinite(finalNorms));
sim = struct();
sim.norms = norms;
sim.controls = controls;
sim.saturated = saturated;
sim.escaped = escaped;
sim.success = success;
sim.successRate = mean(success);
sim.escapeRate = mean(escaped);
sim.saturationRate = nnz(saturated) / max(1, nnz(isfinite(controls)));
if isempty(validFinal)
    sim.medianFinalNorm = Inf;
else
    sim.medianFinalNorm = median(validFinal);
end
sim.modelRhoAK = spectralRadius(model.A + model.B0 * K);
end
