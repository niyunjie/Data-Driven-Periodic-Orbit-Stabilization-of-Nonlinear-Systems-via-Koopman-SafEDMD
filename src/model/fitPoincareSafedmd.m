function model = fitPoincareSafedmd(data, dict, cfg)
%FITPOINCARESAFEDMD Fit z+ = A z + B0 v + Btilde (v kron z).

Zx = liftData(dict, data.trainXi);
Zy = liftData(dict, data.trainEta);
V = data.trainV;
idx0 = abs(V) < 1e-12;

A = ridgeSolve(Zy(:, idx0), Zx(:, idx0), cfg.ridge);

idx = ~idx0;
Theta = [V(idx); Zx(:, idx) .* V(idx)];
Err = Zy(:, idx) - A * Zx(:, idx);
C = ridgeSolve(Err, Theta, cfg.ridge);

model = struct();
model.A = A;
model.B0 = C(:, 1);
model.Btilde = C(:, 2:end);
model.N = dict.N;
model.q = dict.q;
end

function W = ridgeSolve(Y, X, lambda)
W = (Y * X') / (X * X' + lambda * eye(size(X, 1)));
end
