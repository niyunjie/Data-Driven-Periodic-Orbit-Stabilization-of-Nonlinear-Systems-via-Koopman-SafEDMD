function R = rbfValues(Xi, centers, sigma)
%RBFVALUES Gaussian RBF dictionary values.

if isempty(centers)
    R = zeros(0, size(Xi, 2));
    return;
end

M = size(Xi, 2);
C = size(centers, 2);
R = zeros(C, M);
for i = 1:C
    dif = Xi - centers(:, i);
    R(i, :) = exp(-sum(dif.^2, 1) / (2 * sigma^2));
end
end
