function Z = liftData(dict, Xi)
%LIFTDATA Evaluate lifted coordinates z = Phi_hat(xi).

M = size(Xi, 2);
Z = zeros(dict.N, M);
Z(1:dict.q, :) = Xi;
row = dict.q;

for k = 1:size(dict.exponents, 1)
    row = row + 1;
    val = ones(1, M);
    for j = 1:dict.q
        val = val .* Xi(j, :) .^ dict.exponents(k, j);
    end
    Z(row, :) = val;
end

if dict.numRbf > 0
    R = rbfValues(Xi, dict.centers, dict.sigma) - dict.originRbf(:);
    Z(row+1:row+dict.numRbf, :) = R;
end
end
