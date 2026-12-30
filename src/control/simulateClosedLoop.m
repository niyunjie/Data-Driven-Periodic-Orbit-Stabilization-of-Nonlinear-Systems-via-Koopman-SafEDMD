function sim = simulateClosedLoop(sys, dict, model, K, cfg, nTrials, nSteps, radius, seed, keepExample, policy)
%SIMULATECLOSEDLOOP Run true nonlinear closed-loop return simulations.

if nargin < 11, policy = @(z) K*z; end
rng(seed,'twister');
norms = nan(nSteps + 1, nTrials);
controls = nan(nSteps, nTrials);
saturated = false(nSteps, nTrials);
escaped = false(1, nTrials);
success = false(1, nTrials);
example = [];
firstXi = nan(sys.q,nTrials);
firstEta = nan(sys.q,nTrials);

for j = 1:nTrials
    xi = sampleSectionXi(sys.q, radius, 1);
    firstXi(:,j) = xi;
    norms(1, j) = norm(xi);
    xiSeq = nan(sys.q, nSteps + 1);
    xiSeq(:, 1) = xi;
    for k = 1:nSteps
        z = liftData(dict, xi);
        vRaw = policy(z);
        v = max(min(vRaw, cfg.vClip), -cfg.vClip);
        controls(k, j) = v;
        saturated(k, j) = abs(v - vRaw) > 1e-10;
        [eta, ok] = poincareReturn(sys, xi, v, cfg, false);
        if k == 1 && ok, firstEta(:,j) = eta; end
        if ~ok || norm(eta) > sys.escapeRadius || any(~isfinite(eta))
            escaped(j) = true;
            norms(k+1:end, j) = NaN;
            break;
        end
        xi = eta;
        xiSeq(:, k+1) = xi;
        norms(k+1, j) = norm(xi);
    end
    if ~escaped(j) && norms(end, j) < sys.successTol
        success(j) = true;
    end
    if keepExample && isempty(example) && ~escaped(j)
        example = xiSeq;
    end
end

sim = packSimulation(norms, controls, saturated, escaped, success, example);
sim.K = K;
sim.firstXi = firstXi;
sim.firstEta = firstEta;
sim.modelRhoAK = spectralRadius(model.A + model.B0 * K);
end

function sim = packSimulation(norms, controls, saturated, escaped, success, example)
finalNorms = norms(end, :);
sim = struct();
sim.norms = norms;
sim.controls = controls;
sim.saturated = saturated;
sim.escaped = escaped;
sim.success = success;
sim.exampleXi = example;
sim.successRate = mean(success);
sim.escapeRate = mean(escaped);
sim.saturationRate = nnz(saturated) / max(1, nnz(isfinite(controls)));
validFinal = finalNorms(isfinite(finalNorms));
if isempty(validFinal)
    sim.medianFinalNorm = Inf;
else
    sim.medianFinalNorm = median(validFinal);
end
end
