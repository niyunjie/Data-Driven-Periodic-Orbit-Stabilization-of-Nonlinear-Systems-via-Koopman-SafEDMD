function result = runSingleSystem(sys, cfg)
%RUNSINGLESYSTEM Train, control, validate, and plot one system.

ensureDir(cfg.outputDir);
ensureDir(cfg.figureDir);

fprintf('Target section dimension q = %d\n', sys.q);
fprintf('Training samples per control = %d, validation samples = %d\n', ...
    sys.nTrainPerControl, sys.nVal);

data = sampleDataset(sys, cfg);
fprintf('Collected %d training returns and %d validation returns.\n', ...
    size(data.trainXi, 2), size(data.valXi, 2));

candidates = dictionaryCandidates(sys, cfg);
candidateResults = cell(numel(candidates), 1);

for c = 1:numel(candidates)
    dict = buildDictionary(data.trainXi, sys, candidates(c), cfg.seed + 100*c);
    model = fitPoincareSafedmd(data, dict, cfg);
    val = validateModel(model, dict, data);
    baseController = designController(model, dict, sys, cfg);
    bestForDict = evaluateGainScales(sys, dict, model, baseController, val, cfg);
    bestForDict.candidate = candidates(c);
    bestForDict.dict = dict;
    bestForDict.model = model;
    bestForDict.validation = val;
    candidateResults{c} = bestForDict;
    fprintf('  Dictionary %-18s N=%3d valRMSE=%.3e bestSuccess=%.2f rho(AK)=%.3f\n', ...
        candidates(c).label, dict.N, val.xiRmse, bestForDict.selection.successRate, ...
        bestForDict.theory.rhoAK);
end

best = chooseBestCandidate(candidateResults);
fprintf('Selected dictionary %s, gain scale %.2f.\n', best.candidate.label, best.gainScale);

best.theory = checkTheory(sys, best.dict, best.model, best.K, cfg, true);
closed = simulateClosedLoop(sys, best.dict, best.model, best.K, cfg, ...
    sys.nTrials, sys.nSteps, sys.testRadius, cfg.seed + 301, true);
open = simulateOpenLoop(sys, cfg, sys.nTrials, sys.nSteps, sys.testRadius, cfg.seed + 301);
radiusSweep = runRadiusSweep(sys, best.dict, best.model, best.K, cfg);

result = struct();
result.system = sys;
result.data = data;
result.candidateResults = candidateResults;
result.selected = best;
result.closedLoop = closed;
result.openLoop = open;
result.radiusSweep = radiusSweep;
result.summary = summarizeResult(sys, best, closed, open);

plotSystemResults(result, cfg);
save(fullfile(cfg.outputDir, [sys.name '_result.mat']), 'result', '-v7.3');

writeRadiusSweep(result, cfg);

fprintf('Final closed-loop success %.2f, open-loop success %.2f, median final %.3e.\n', ...
    result.summary.closedSuccess, result.summary.openSuccess, result.summary.closedMedianFinal);
fprintf('Sampled diagnostic %s | Schur=%d, margin=%.3e, residual ratio=%.3e.\n', ...
    best.theory.status, result.summary.schur, result.summary.smallGainMargin, result.summary.cbarK);
end
