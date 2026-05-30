function q = robustPercentile(X, pct, dim)
if nargin < 3
    dim = 1;
end
try
    q = prctile(X, pct, dim);
catch
    if dim == 1
        q = nan(1, size(X, 2));
        for j = 1:size(X, 2)
            v = sort(X(isfinite(X(:, j)), j));
            q(j) = percentileVector(v, pct);
        end
    else
        q = nan(size(X, 1), 1);
        for i = 1:size(X, 1)
            v = sort(X(i, isfinite(X(i, :))));
            q(i) = percentileVector(v, pct);
        end
    end
end
end

function y = percentileVector(v, pct)
if isempty(v)
    y = NaN;
    return;
end
idx = 1 + (numel(v) - 1) * pct / 100;
lo = floor(idx);
hi = ceil(idx);
if lo == hi
    y = v(lo);
else
    y = v(lo) + (idx - lo) * (v(hi) - v(lo));
end
end
