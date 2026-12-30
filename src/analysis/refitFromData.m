function result = refitFromData(sys, cfg, data, opts)
%REFITFROMDATA Refit dictionaries/controllers from a supplied dataset.

if nargin < 4
    opts = struct();
end
if ~isfield(opts, 'nTrials'); opts.nTrials = min(sys.nTrials, 80); end
if ~isfield(opts, 'nSteps'); opts.nSteps = sys.nSteps; end
if ~isfield(opts, 'radius'); opts.radius = sys.testRadius; end
if ~isfield(opts, 'seed'); opts.seed = cfg.seed + 9100; end
if ~isfield(opts, 'estimateResidual'); opts.estimateResidual = true; end
if ~isfield(opts, 'keepExample'); opts.keepExample = false; end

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
end

best = chooseBestCandidate(candidateResults);
best.theory = checkTheory(sys, best.dict, best.model, best.K, cfg, opts.estimateResidual);
closed = simulateClosedLoop(sys, best.dict, best.model, best.K, cfg, ...
    opts.nTrials, opts.nSteps, opts.radius, opts.seed, opts.keepExample);
open = simulateOpenLoop(sys, cfg, opts.nTrials, opts.nSteps, opts.radius, opts.seed);

result = struct();
result.system = sys;
result.data = data;
result.candidateResults = candidateResults;
result.selected = best;
result.closedLoop = closed;
result.openLoop = open;
result.summary = summarizeResult(sys, best, closed, open);
end
