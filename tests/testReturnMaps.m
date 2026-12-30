function tests = testReturnMaps
%TESTRETURNMAPS Numerical checks on the return map and feedback designs.
tests = functiontests(localfunctions);
end

function setupOnce(testCase)
root = fileparts(fileparts(mfilename('fullpath')));
originalPath = path;
originalRng = rng;
testCase.addTeardown(@path,originalPath);
testCase.addTeardown(@rng,originalRng);
addpath(genpath(fullfile(root,'src')));
cfg = defaultConfig('quick',root);
sys = makeSystem('unstable_hopf',cfg);
testCase.TestData.cfg = cfg;
testCase.TestData.sys = sys;
end

function testPeriodicPoints(testCase)
cfg = testCase.TestData.cfg;
sys = testCase.TestData.sys;
assert(sys.targetDefect<1e-5);
bad = sys; bad.stateToXi = @(x) x(1)-1+0.1;
expectError(@() checkReturnTarget(bad,cfg),'cycle:InvalidTarget');
forced = makeSystem('forced_vdp',cfg);
assert(forced.targetDefect<1e-9 && norm(forced.p(1:2)-[-0.0958884;-0.4315269])<1e-5);
end

function testHopfJacobian(testCase)
cfg = testCase.TestData.cfg;
sys = testCase.TestData.sys;
[J,Jhalf] = returnJacobian(sys,cfg);
a = exp(0.08*2*pi);
assert(norm(J-[a 0.5*(a-1)])<1e-3 && norm(J-Jhalf)<1e-3);
end

function [m,dict,d,cfg] = scalarModel(testCase)
cfg = testCase.TestData.cfg;
sys = testCase.TestData.sys;
% Exact scalar bilinear dynamics, deliberately no regularization.
cfg.ridge = 0;
d.trainXi = repmat([-0.2 0.1 0.2],1,3);
d.trainV = repelem([-1 0 1],3);
d.trainEta = 1.2*d.trainXi+0.4*d.trainV-0.3*d.trainV.*d.trainXi;
cand = struct('label','linear','polyDegree',1,'numRbf',0);
dict = buildDictionary(d.trainXi,sys,cand,11);
m = fitPoincareSafedmd(d,dict,cfg);
end

function testIdentification(testCase)
[m,~,d,cfg] = scalarModel(testCase);
assert(norm([m.A m.B0 m.Btilde]-[1.2 0.4 -0.3])<1e-12);
assert(norm(predictLift(m,d.trainXi,d.trainV)-d.trainEta)<1e-12);
d.trainEta = d.trainEta+0.3*d.trainV.*d.trainXi;
for staged = [false true]
    lin = fitReturnBaseline(d,cfg,staged);
    assert(norm([lin.A lin.B0 lin.Btilde]-[1.2 0.4 0])<1e-12);
end
end

function testResidualChecks(testCase)
sys = testCase.TestData.sys;
[m,dict,d,cfg] = scalarModel(testCase);
% Closed-loop probes never silently drop failures or assume a residual.
K = -2;
none = checkTheory(sys,dict,m,K,cfg,false);
assert(isnan(none.smallGainMargin) && none.status=="not_evaluated");
screen.firstXi = [0.1 -0.15];
screen.firstEta = predictLift(m,screen.firstXi,K*screen.firstXi);
screen.saturated = false(1,2);
valid = checkTheory(sys,dict,m,K,cfg,false,screen);
assert(valid.status=="positive_sampled_margin" && valid.cbarK<1e-12);
screen.firstEta(2) = NaN;
invalid = checkTheory(sys,dict,m,K,cfg,false,screen);
assert(invalid.status=="invalid_return" && isnan(invalid.smallGainMargin));
limited = cfg; limited.vClip = 0.01;
sat = checkTheory(sys,dict,m,K,limited,true);
assert(sat.status=="input_bound_exceeded" && isnan(sat.smallGainMargin));
cand = struct('label','poly_rbf','polyDegree',3,'numRbf',5);
lift = buildDictionary(d.trainXi,sys,cand,11);
assert(norm(liftData(lift,0))==0);
end

function testProjectedControl(testCase)
[m,~,d,cfg] = scalarModel(testCase);
K = -2;
d.trainEta = d.trainEta+0.3*d.trainV.*d.trainXi;
lin = fitReturnBaseline(d,cfg,true);
% Projected control has the intended derivative and solves the scalar QP.
ctrl = struct('Kbase',K,'Q',3,'R',0.7);
aug = m; aug.A = [1.2 -0.8;0 0.5]; aug.B0 = [0.4;0];
aug.Btilde = [-0.3 0.7;0 0]; aug.N = 2;
u = @(x) projectedInput([x;x^2],aug,ctrl);
h = 1e-5;
assert(abs((u(h)-u(-h))/(2*h)-K)<1e-7);
x = 0.1; b = 0.4-0.3*x+0.7*x^2;
assert(abs(b*ctrl.Q*(b*u(x)-0.4*K*x-0.8*x^2)+ctrl.R*(u(x)-K*x))<1e-12);
assert(abs(projectedInput(x,lin,ctrl)-K*x)<1e-12);
end

function testPairedComparison(testCase)
cfg = testCase.TestData.cfg;
sys = testCase.TestData.sys;
[J,Jhalf] = returnJacobian(sys,cfg);
% Small end-to-end comparison validates pairing and policy separation.
sys.nTrainPerControl = 12; sys.nVal = 10; sys.nTrials = 3; sys.nSteps = 3;
sys.auditJ = J; sys.auditJhalf = Jhalf;
[S,T] = compareReturnModels(sys,cfg);
assert(height(S)==8 && height(T)==24);
assert(numel(unique(S.valXiRmse(6:8)))==1 && S.rhoAK(7)==S.rhoAK(8));
assert(all(isnan([S.rhoSectionFit(1),S.tangentDefect(1)])));
assert(all(S.tangentDefect(2:5)==0));
idx = [2:5 7 8];
assert(all(abs(S.rhoSectionFit(idx)-S.rhoAK(idx))<1e-12));
assert(S.tangentDefect(7)==S.tangentDefect(8));
assert(all(T.xi1==repmat(T.xi1(1:3),8,1)));
assert(~any(T.reduced & T.escaped));
end

function expectError(f,identifier)
try
    f();
catch err
    assert(strcmp(err.identifier,identifier),'Unexpected error: %s',err.message);
    return;
end
error('Expected %s',identifier);
end
