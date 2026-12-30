function model = fitReturnBaseline(data, cfg, staged)
%FITRETURNBASELINE State coordinates, additive input, no intercept.
% staged = true uses the same zero-input fit as fitPoincareSafedmd.
X = data.trainXi;
Y = data.trainEta;
v = data.trainV;
q = size(X,1);
solve = @(T,H) (T*H') / (H*H' + cfg.ridge*eye(size(H,1)));
if staged
    zero = abs(v) < 1e-12;
    A = solve(Y(:,zero), X(:,zero));
    B = solve(Y(:,~zero)-A*X(:,~zero), v(~zero));
else
    AB = solve(Y,[X; v]);
    A = AB(:,1:q);
    B = AB(:,end);
end
model = struct('A',A,'B0',B,'Btilde',zeros(q),'N',q,'q',q);
end
