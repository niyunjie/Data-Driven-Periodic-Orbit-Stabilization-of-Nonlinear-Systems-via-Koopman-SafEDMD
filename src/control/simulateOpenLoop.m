function sim = simulateOpenLoop(sys, cfg, nTrials, nSteps, radius, seed)
%SIMULATEOPENLOOP Run uncontrolled return simulations for comparison.

rng(seed,'twister');
norms = nan(nSteps + 1, nTrials);
escaped = false(1, nTrials);
success = false(1, nTrials);
example = [];
firstXi = nan(sys.q,nTrials);

for j = 1:nTrials
    xi = sampleSectionXi(sys.q, radius, 1);
    firstXi(:,j) = xi;
    norms(1, j) = norm(xi);
    xiSeq = nan(sys.q, nSteps + 1);
    xiSeq(:, 1) = xi;
    for k = 1:nSteps
        [eta, ok] = poincareReturn(sys, xi, 0, cfg, false);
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
    if isempty(example) && ~escaped(j)
        example = xiSeq;
    end
end

controls = zeros(nSteps, nTrials);
saturated = false(nSteps, nTrials);
sim = packSimulation(norms, controls, saturated, escaped, success, example);
sim.firstXi = firstXi;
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
sim.saturationRate = mean(saturated(:));
validFinal = finalNorms(isfinite(finalNorms));
if isempty(validFinal)
    sim.medianFinalNorm = Inf;
else
    sim.medianFinalNorm = median(validFinal);
end
end
