function val = validateModel(model, dict, data)
%VALIDATEMODEL One-step validation on held-out Poincare returns.

Zx = liftData(dict, data.valXi);
Zy = liftData(dict, data.valEta);
Zpred = predictLift(model, Zx, data.valV);
R = Zy - Zpred;
xiErr = data.valEta - Zpred(1:dict.q, :);

val = struct();
val.liftRmse = sqrt(mean(sum(R.^2, 1)));
val.xiRmse = sqrt(mean(sum(xiErr.^2, 1)));
val.relativeLiftRmse = val.liftRmse / max(sqrt(mean(sum(Zy.^2, 1))), 1e-12);
val.maxResidualRatio = max(sqrt(sum(R.^2, 1)) ./ ...
    max(sqrt(sum(Zx.^2, 1)) + abs(data.valV), 1e-10));
end
