function [summary, trials] = compareReturnModels(sys,cfg)
%COMPARERETURNMODELS One fresh train/validation/test split, common to all arms.
% No gain sweep. Neither the plant Jacobian nor test outcomes select a gain.
data = sampleDataset(sys,cfg);
nTrain = size(data.trainXi,2);
nVal = size(data.valXi,2);
assert(nTrain == numel(cfg.trainControls)*sys.nTrainPerControl && nVal == sys.nVal, ...
    'cycle:InsufficientData','Incomplete split for %s. Inspect rejected returns.',sys.name);
cand = struct('label','linear','polyDegree',1,'numRbf',0);
identity = buildDictionary(data.trainXi,sys,cand,cfg.seed);
cand.polyDegree = 2;
cand.label = 'poly2';
quadratic = buildDictionary(data.trainXi,sys,cand,cfg.seed);
joint = fitReturnBaseline(data,cfg,false);
additive = fitReturnBaseline(data,cfg,true);
bilinear = fitPoincareSafedmd(data,identity,cfg);
lifted = fitPoincareSafedmd(data,quadratic,cfg);
methods = ["open","joint_linear","staged_linear","bilinear","projected", ...
           "quadratic","tangent","tangent_projected"];
models = {[],joint,additive,bilinear,bilinear,lifted,lifted,lifted};
testSeed = cfg.seed + 10000;
rows = cell(numel(methods),1);
raw = cell(size(rows));
for i = 1:numel(methods)
    method = methods(i);
    rmse = NaN;
    rho = NaN;
    rhoSection = NaN;
    tangentDefect = NaN;
    if method == "open"
        sim = simulateOpenLoop(sys,cfg,sys.nTrials,sys.nSteps,sys.testRadius,testSeed);
        initialStates = sim.firstXi;
        start = sim.norms(1,:);
        K = zeros(1,sys.q);
    else
        model = models{i};
        dict = identity;
        if model.N > sys.q, dict = quadratic; end
        val = validateModel(model,dict,data);
        rmse = val.xiRmse;
        designModel = model;
        designDict = dict;
        if startsWith(method,"tangent")
            % For monomials of degree >= 2, Dz(0) = [I; 0].
            designModel = struct('A',model.A(1:sys.q,1:sys.q), ...
                'B0',model.B0(1:sys.q,:));
            designDict = identity;
        end
        controller = designController(designModel,designDict,sys,cfg);
        K = [controller.Kbase,zeros(1,dict.N-designDict.N)];
        policy = @(z) K*z;
        if endsWith(method,"projected")
            policy = @(z) projectedInput(z,model,controller);
        end
        sim = simulateClosedLoop(sys,dict,model,K,cfg,sys.nTrials,sys.nSteps, ...
            sys.testRadius,testSeed,false,policy);
        assert(isequal(initialStates,sim.firstXi),'cycle:Pairing','Initial states differ.');
        rho = spectralRadius(designModel.A+designModel.B0*controller.Kbase);
        % Actual section feedback re-lifts the measured xi at each crossing.
        % For these two dictionaries D Phi(0) = [I; 0]. The lower rows of
        % D(Phi o F_cl)(0) should vanish at an exact fixed point.
        q = sys.q;
        columns = model.A(:,1:q) + model.B0*K(:,1:q);
        rhoSection = spectralRadius(columns(1:q,:));
        tangentDefect = norm(columns(q+1:end,:),2);
    end
    % Plant derivatives are used for diagnostics only, after policy design.
    tangent = [eye(sys.q);K(1:sys.q)];
    rhoPlant = spectralRadius(sys.auditJ*tangent);
    rhoHalf = spectralRadius(sys.auditJhalf*tangent);
    final = sim.norms(end,:);
    reduced = sim.success & final < 0.1*start;
    effort = sum(sim.controls.^2,1);
    effort(sim.escaped) = NaN; % A truncated run is not a cheap run.
    trial = table((1:sys.nTrials)',start',final',sim.escaped',reduced',effort', ...
        'VariableNames',{'trial','initialNorm','finalNorm','escaped','reduced','sumV2'});
    trial.system = repmat(string(sys.name),sys.nTrials,1);
    trial.seed = repmat(cfg.seed,sys.nTrials,1);
    trial.method = repmat(method,sys.nTrials,1);
    trial.xi1 = initialStates(1,:)';
    trial.xi2 = nan(sys.nTrials,1);
    if sys.q==2, trial.xi2 = initialStates(2,:)'; end
    raw{i} = trial;
    row = struct('system',string(sys.name),'seed',cfg.seed,'method',method, ...
        'trainCount',nTrain,'validationCount',nVal,'nTrials',sys.nTrials, ...
        'trainAttempts',sum(data.trainAttempts),'validationAttempts',data.valAttempts, ...
        'steps',sys.nSteps,'testRadius',sys.testRadius,'successTol',sys.successTol, ...
        'targetDefect',sys.targetDefect,'valXiRmse',rmse,'rhoAK',rho, ...
        'rhoSectionFit',rhoSection,'tangentDefect',tangentDefect, ...
        'plantRhoFD',rhoPlant,'plantRhoFDhalf',rhoHalf, ...
        'successCount',nnz(sim.success),'reducedCount',nnz(reduced), ...
        'escapeCount',nnz(sim.escaped),'saturationRate',sim.saturationRate, ...
        'medianSumV2Reduced',median(effort(reduced)));
    rows{i} = row;
end
summary = struct2table(vertcat(rows{:}));
trials = vertcat(raw{:});
end
