function sweep = runRadiusSweep(sys, dict, model, K, cfg)
%RUNRADIUSSWEEP Estimate local attraction behavior over initial radii.

scales = cfg.radiusScales(:)';
radii = sys.testRadius * scales;
closedSuccess = zeros(size(radii));
openSuccess = zeros(size(radii));
closedFinal = zeros(size(radii));
openFinal = zeros(size(radii));
closedEscape = zeros(size(radii));
openEscape = zeros(size(radii));

for i = 1:numel(radii)
    closed = simulateClosedLoop(sys, dict, model, K, cfg, cfg.nRadiusTrials, ...
        sys.nSteps, radii(i), cfg.seed + 700 + i, false);
    open = simulateOpenLoop(sys, cfg, cfg.nRadiusTrials, sys.nSteps, ...
        radii(i), cfg.seed + 800 + i);
    closedSuccess(i) = closed.successRate;
    openSuccess(i) = open.successRate;
    closedFinal(i) = closed.medianFinalNorm;
    openFinal(i) = open.medianFinalNorm;
    closedEscape(i) = closed.escapeRate;
    openEscape(i) = open.escapeRate;
end

sweep = struct();
sweep.radii = radii;
sweep.scales = scales;
sweep.closedSuccess = closedSuccess;
sweep.openSuccess = openSuccess;
sweep.closedMedianFinal = closedFinal;
sweep.openMedianFinal = openFinal;
sweep.closedEscape = closedEscape;
sweep.openEscape = openEscape;
end
