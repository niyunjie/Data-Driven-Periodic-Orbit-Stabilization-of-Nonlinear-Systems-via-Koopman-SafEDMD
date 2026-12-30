function [J,Jhalf] = returnJacobian(sys,cfg)
%RETURNJACOBIAN Diagnostic derivative of the simulated return at (xi,v)=(0,0).
% The same numerical map and target as in the nonlinear rollouts are used.
J = estimate(sys,cfg,1e-4);
Jhalf = estimate(sys,cfg,5e-5);
end

function J = estimate(sys,cfg,h)
J = nan(sys.q,sys.q+1);
for j = 1:(sys.q+1)
    d = zeros(sys.q+1,1);
    d(j) = h;
    [yp,okp] = poincareReturn(sys,d(1:sys.q),d(end),cfg,false);
    [ym,okm] = poincareReturn(sys,-d(1:sys.q),-d(end),cfg,false);
    assert(okp && okm && all(isfinite([yp;ym])), ...
        'cycle:JacobianFailed','Invalid local return for %s.',sys.name);
    J(:,j) = (yp-ym)/(2*h);
end
end
