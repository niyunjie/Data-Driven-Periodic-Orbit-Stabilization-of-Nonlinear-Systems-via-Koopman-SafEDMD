function controller = designController(model, dict, sys, cfg)
%DESIGNCONTROLLER Lifted LQR-style feedback v = K z.

N = dict.N;
Q = sys.lqrQFeature * eye(N);
Q(1:sys.q, 1:sys.q) = sys.lqrQState * eye(sys.q);
R = sys.lqrR;

[Kplace, placeOk] = sisoPolePlacement(model.A, model.B0);
[Klqr, lqrOk] = discreteLqrIter(model.A, model.B0, Q, R, cfg);

if placeOk && (~lqrOk || spectralRadius(model.A + model.B0 * Kplace) <= spectralRadius(model.A + model.B0 * Klqr))
    K = Kplace;
elseif lqrOk
    K = Klqr;
else
    K = zeros(1, N);
    K(1:sys.q) = coordinateFallbackGain(model, sys);
end

controller = struct();
controller.Kbase = K;
controller.Q = Q;
controller.R = R;
end

function [K, ok] = sisoPolePlacement(A, B)
N = size(A, 1);
K = zeros(1, N);
ok = false;

if size(B, 2) ~= 1 || N > 10
    return;
end

C = zeros(N, N);
C(:, 1) = B;
for i = 2:N
    C(:, i) = A * C(:, i-1);
end

if rank(C, 1e-8) < N || cond(C) > 1e10
    return;
end

poles = linspace(0.18, 0.55, N);
coeffs = poly(poles);
phiA = zeros(N);
for i = 1:(N + 1)
    power = N + 1 - i;
    if power == 0
        phiA = phiA + coeffs(i) * eye(N);
    else
        phiA = phiA + coeffs(i) * (A ^ power);
    end
end

eN = zeros(1, N);
eN(end) = 1;
Kstandard = eN * (C \ phiA);
K = -Kstandard;
ok = all(isfinite(K)) && spectralRadius(A + B * K) < 0.98;
end

function kx = coordinateFallbackGain(model, sys)
Aq = model.A(1:sys.q, 1:sys.q);
Bq = model.B0(1:sys.q, :);
if sys.q == 1
    b = Bq(1);
    if abs(b) < 1e-8
        kx = -0.5;
    else
        kx = (0.35 - Aq(1, 1)) / b;
    end
else
    kx = -0.25 * Bq';
end
end

function [K, ok] = discreteLqrIter(A, B, Q, R, cfg)
P = Q;
ok = true;
K = zeros(size(B'));

for k = 1:cfg.riccatiMaxIter
    S = R + B' * P * B;
    if rcond(S) < 1e-12
        ok = false;
        return;
    end
    Knew = -(S \ (B' * P * A));
    Pnew = Q + A' * P * A - A' * P * B * (S \ (B' * P * A));
    Pnew = 0.5 * (Pnew + Pnew');
    if norm(Pnew - P, 'fro') / max(norm(P, 'fro'), 1e-12) < cfg.riccatiTol
        K = Knew;
        return;
    end
    P = Pnew;
    K = Knew;
    if any(~isfinite(P(:))) || norm(P, 'fro') > 1e14
        ok = false;
        return;
    end
end
ok = false; % An iteration cutoff is not Riccati convergence.
end
