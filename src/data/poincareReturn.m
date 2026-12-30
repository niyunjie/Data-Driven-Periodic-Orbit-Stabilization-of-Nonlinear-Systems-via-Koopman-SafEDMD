function [eta, ok, traj] = poincareReturn(sys, xi, vNorm, cfg, keepTrajectory)
%POINCARERETURN Integrate one return under normalized constant input vNorm.

if nargin < 5
    keepTrajectory = false;
end

u = sys.inputScale * vNorm;
x0 = sys.xiToState(xi);
opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol);
traj = [];

try
    if strcmpi(sys.returnMode, 'fixed')
        if keepTrajectory
            tGrid = linspace(0, sys.period, 180);
            [T, X] = ode45(@(t, x) sys.ode(t, x, u), tGrid, x0, opts);
        else
            [T, X] = ode45(@(t, x) sys.ode(t, x, u), [0, sys.period], x0, opts); %#ok<ASGLU>
        end
        xEnd = X(end, :)';
        if sys.n == 3
            xEnd(3) = 0;
        end
        eta = sys.stateToXi(xEnd);
        % ode45 may stop with a warning and still return a finite partial path.
        ok = all(isfinite(eta)) && abs(T(end)-sys.period) <= 16*eps(max(1,sys.period));
        if keepTrajectory
            traj = struct('T', T, 'X', X, 'v', vNorm);
        end
    elseif strcmpi(sys.returnMode, 'event')
        [xEnd, ok, T, X] = integratePlanarEvent(sys.ode, x0, u, sys.eventDirection, sys.tMax, cfg);
        eta = sys.stateToXi(xEnd);
        if keepTrajectory
            traj = struct('T', T, 'X', X, 'v', vNorm);
        end
    elseif strcmpi(sys.returnMode, 'section')
        [xEnd, ok, T, X] = integrateSectionReturns(sys, x0, u, cfg, keepTrajectory);
        eta = sys.stateToXi(xEnd);
        if keepTrajectory
            traj = struct('T', T, 'X', X, 'v', vNorm);
        end
    else
        error('Unknown return mode: %s', sys.returnMode);
    end
catch
    eta = nan(sys.q, 1);
    ok = false;
end
end

function [xEnd, ok, Tall, Xall] = integrateSectionReturns(sys, x0, u, cfg, keepTrajectory)
returnCount = 1;
if isfield(sys, 'returnCount')
    returnCount = sys.returnCount;
end

x = x0(:);
Tall = [];
Xall = [];
tOffset = 0;
ok = true;

for k = 1:returnCount
    f0 = sys.ode(0, x, u);
    xStart = x + 1e-7 * f0 / max(norm(f0), 1e-12);
    opts = odeset('RelTol', cfg.odeRelTol, 'AbsTol', cfg.odeAbsTol, ...
        'Events', @(t, y) sectionEvent(t, y, sys.section.normal, sys.section.point, sys.eventDirection));
    [T, X, TE, XE] = ode45(@(t, y) sys.ode(t, y, u), [0, sys.tMax], xStart, opts);
    if isempty(TE)
        ok = false;
        xEnd = X(end, :)';
        if keepTrajectory
            Tall = [Tall; tOffset + T(:)]; %#ok<AGROW>
            Xall = [Xall; X]; %#ok<AGROW>
        end
        return;
    end

    if keepTrajectory
        Tall = [Tall; tOffset + T(:)]; %#ok<AGROW>
        Xall = [Xall; X]; %#ok<AGROW>
        tOffset = Tall(end);
    end
    x = XE(end, :)';
end

xEnd = x;
end

function [value, isterminal, direction] = sectionEvent(~, x, normal, point, eventDirection)
value = normal(:)' * (x(:) - point(:));
isterminal = 1;
direction = eventDirection;
end
