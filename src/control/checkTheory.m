function theory = checkTheory(sys, dict, model, K, cfg, estimateResidual)
%CHECKTHEORY Compute Schur and Lyapunov small-gain diagnostics.

AK = model.A + model.B0 * K;
rhoAK = spectralRadius(AK);
isSchur = isfinite(rhoAK) && rhoAK < 1 - 1e-6;

Q = sys.lqrQFeature * eye(dict.N);
Q(1:sys.q, 1:sys.q) = sys.lqrQState * eye(sys.q);

P = nan(dict.N);
alpha = NaN;
smallGainMargin = -Inf;
epsRho = NaN;
rhoZ = estimateLiftRadius(dict, sys.testRadius, 300);

if estimateResidual
    cbarK = estimateClosedLoopResidual(sys, dict, model, K, cfg);
else
    cbarK = 0.05;
end

if isSchur
    [P, ok] = solveDiscreteLyapunovIter(AK, Q, cfg);
    if ok
        bK = norm(model.Btilde, 2) * norm(K, 2);
        epsRho = bK * rhoZ + cbarK;
        smallGainMargin = min(eig(Q)) - ...
            (2 * norm(AK' * P, 2) * epsRho + norm(P, 2) * epsRho^2);
        alpha = smallGainMargin;
    end
end

theory = struct();
theory.AK = AK;
theory.rhoAK = rhoAK;
theory.isSchur = isSchur;
theory.Q = Q;
theory.P = P;
theory.alpha = alpha;
theory.smallGainMargin = smallGainMargin;
theory.rhoZ = rhoZ;
theory.cbarK = cbarK;
theory.epsRho = epsRho;
end

function rho = estimateLiftRadius(dict, xiRadius, n)
Xi = sampleSectionXi(dict.q, xiRadius, n);
Z = liftData(dict, Xi);
rho = max(sqrt(sum(Z.^2, 1)));
end

function cbar = estimateClosedLoopResidual(sys, dict, model, K, cfg)
n = cfg.nTheorySamples;
ratios = nan(1, n);
for i = 1:n
    xi = sampleSectionXi(sys.q, sys.testRadius, 1);
    z = liftData(dict, xi);
    v = K * z;
    v = max(min(v, cfg.vClip), -cfg.vClip);
    [eta, ok] = poincareReturn(sys, xi, v, cfg, false);
    if ok
        zTrue = liftData(dict, eta);
        zPred = predictLift(model, z, v);
        ratios(i) = norm(zTrue - zPred) / max(norm(z), cfg.minTheoryDenom);
    end
end
cbar = max(ratios(isfinite(ratios)));
if isempty(cbar) || ~isfinite(cbar)
    cbar = Inf;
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
