function m = robustMedian(X, dim)
if nargin < 2
    dim = 1;
end
try
    m = median(X, dim, 'omitnan');
catch
    X = sort(X, dim);
    if dim == 1
        m = nan(1, size(X, 2));
        for j = 1:size(X, 2)
            v = X(:, j);
            v = v(isfinite(v));
            if ~isempty(v)
                m(j) = median(v);
            end
        end
    else
        m = nan(size(X, 1), 1);
        for i = 1:size(X, 1)
            v = X(i, :);
            v = v(isfinite(v));
            if ~isempty(v)
                m(i) = median(v);
            end
        end
    end
end
end
