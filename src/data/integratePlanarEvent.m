function [xEnd, ok, T, X] = integratePlanarEvent(ode, x0, u, direction, tMax, cfg)
%INTEGRATEPLANAREVENT Integrate until the next y = 0 crossing.

f0 = ode(0, x0, u);
step = 1e-7 * f0 / max(norm(f0), 1e-12);
xStart = x0(:) + step;
opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol, ...
    'Events', @(t, x) yCrossEvent(t, x, direction));
[T, X, TE, XE] = ode45(@(t, x) ode(t, x, u), [0, tMax], xStart, opts);

if isempty(TE)
    ok = false;
    xEnd = X(end, :)';
else
    ok = true;
    xEnd = XE(end, :)';
end
end

function [value, isterminal, direction] = yCrossEvent(~, x, eventDirection)
value = x(2);
isterminal = 1;
direction = eventDirection;
end
