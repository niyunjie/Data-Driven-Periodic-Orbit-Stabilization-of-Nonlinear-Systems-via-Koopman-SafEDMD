function Znext = predictLift(model, Z, V)
%PREDICTLIFT Apply the learned bilinear lifted model.

Znext = model.A * Z + model.B0 * V + model.Btilde * (Z .* V);
end
