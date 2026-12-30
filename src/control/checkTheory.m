function theory = checkTheory(sys, dict, model, K, cfg, estimateResidual, screen)
%CHECKTHEORY A finite-sample diagnostic, never a uniform error certificate.
% Screening reuses held rollouts. Final reporting uses a separate deterministic
% set of probes, including the boundary, with no dependence on global RNG state.
AK = model.A + model.B0*K;
rhoAK = spectralRadius(AK);
isSchur = isfinite(rhoAK) && rhoAK < 1-1e-6;
Q = sys.lqrQFeature*eye(dict.N);
Q(1:sys.q,1:sys.q) = sys.lqrQState*eye(sys.q);
P = nan(dict.N);
rhoZ = liftRadiusBound(dict,sys.testRadius);
maxInput = norm(K,2)*rhoZ;
margin = NaN;
epsRho = NaN;
cbar = NaN;
invalid = 0;

if estimateResidual
    X = sectionProbes(sys.q,sys.testRadius,cfg.nTheorySamples);
    Y = nan(size(X));
    for i = 1:size(X,2)
        v = K*liftData(dict,X(:,i));
        if abs(v) > cfg.vClip, continue; end
        [eta,ok] = poincareReturn(sys,X(:,i),v,cfg,false);
        if ok, Y(:,i) = eta; end
    end
elseif nargin >= 7
    X = screen.firstXi;
    Y = screen.firstEta;
    Y(:,screen.saturated(1,:)) = NaN;
else
    X = zeros(sys.q,0);
    Y = X;
end

count = size(X,2);
if count > 0
    Z = liftData(dict,X);
    den = vecnorm(Z);
    ratios = vecnorm(liftData(dict,Y)-predictLift(model,Z,K*Z))./max(den,cfg.minTheoryDenom);
    invalid = nnz(~isfinite(ratios) | den < cfg.minTheoryDenom);
    if invalid == 0, cbar = max(ratios); end
end

if ~isSchur
    status = "not_schur";
elseif maxInput > cfg.vClip
    status = "input_bound_exceeded";
elseif count == 0
    status = "not_evaluated";
elseif invalid > 0
    status = "invalid_return";
else
    [P,ok] = solveDiscreteLyapunovIter(AK,Q,cfg);
    status = "lyapunov_failed";
    if ok
        epsRho = norm(model.Btilde,2)*norm(K,2)*rhoZ + cbar;
        margin = min(eig(Q)) - 2*norm(AK'*P,2)*epsRho - norm(P,2)*epsRho^2;
        status = "nonpositive_margin";
        if isfinite(margin) && margin > 0, status = "positive_sampled_margin"; end
    end
end
theory = struct('AK',AK,'rhoAK',rhoAK,'isSchur',isSchur,'Q',Q,'P',P, ...
    'alpha',margin,'smallGainMargin',margin,'rhoZ',rhoZ,'cbarK',cbar, ...
    'epsRho',epsRho,'maxInputBound',maxInput,'probeCount',count, ...
    'invalidProbes',invalid,'status',status);
end

function rho = liftRadiusBound(dict,r)
% Each degree-d block has squared norm <= r^(2d) by the multinomial theorem.
% The centered Gaussian is bounded by 1 and is exp(-1/2)/sigma Lipschitz.
degrees = 1:dict.polyDegree;
rbf = min(1,exp(-0.5)*r/dict.sigma);
rho = sqrt(sum(r.^(2*degrees))+dict.numRbf*rbf^2);
end

function X = sectionProbes(q,r,n)
assert(n>=4,'cycle:ProbeCount','Use at least four residual probes.');
if q == 1
    X = r*[-linspace(1,1/n,floor(n/2)),linspace(1/n,1,ceil(n/2))];
else
    m = ceil(n/2);
    angles = [2*pi*(0:m-1)/m,pi*(3-sqrt(5))*(1:(n-m))];
    radii = r*[ones(1,m),sqrt(((1:(n-m))-0.5)/(n-m))];
    X = radii.*[cos(angles);sin(angles)];
end
end

function [P, ok] = solveDiscreteLyapunovIter(A, Q, cfg)
P = Q;
ok = true;
for k = 1:cfg.lyapMaxIter
    Pnew = Q + A' * P * A;
    Pnew = 0.5 * (Pnew + Pnew');
    if norm(Pnew - P, 'fro') / max(norm(P, 'fro'), 1e-12) < cfg.lyapTol
        P = Pnew;
        return;
    end
    P = Pnew;
    if any(~isfinite(P(:))) || norm(P, 'fro') > 1e14
        ok = false;
        return;
    end
end
ok = false;
end
