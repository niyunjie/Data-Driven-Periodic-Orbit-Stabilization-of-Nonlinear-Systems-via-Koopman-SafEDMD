function [systems,catalog] = makeCatalog(cfg)
%MAKECATALOG Validate each target and record the measured return time.
names = cfg.systemNames;
assert(numel(unique(names))==numel(names),'cycle:DuplicateSystem','Duplicate system.');
systems = cell(1,numel(names));
rows = cell(size(systems));
for k=1:numel(names)
    sys = makeSystem(names{k},cfg);
    systems{k} = sys;
    zero = zeros(sys.q,1);
    [~,ok,arc] = poincareReturn(sys,zero,0,cfg,true);
    speed = sys.ode(0,sys.p,0);
    count = 1;
    switch sys.returnMode
        case 'event'
            directedSpeed = sys.eventDirection*speed(2);
        case 'section'
            directedSpeed = sys.eventDirection*dot(sys.section.normal,speed);
            count = sys.returnCount;
        case 'fixed'
            directedSpeed = speed(3);
    end
    assert(ok && isfinite(arc.T(end)) && arc.T(end)>0 && ...
        isfinite(directedSpeed) && directedSpeed>0 && ...
        norm(sys.xiToState(zero)-sys.p)<1e-9 && norm(sys.stateToXi(sys.p))<1e-9, ...
        'cycle:InvalidSection','Invalid target coordinates, orientation or timing for %s.',sys.name);
    rows{k} = struct('system',string(sys.name),'category',string(sys.category), ...
        'label',string(sys.label),'map',string(sys.returnMode),'dimension',sys.q, ...
        'returnsPerStep',count,'returnTime',arc.T(end),'directedSpeed',directedSpeed, ...
        'targetDefect',sys.targetDefect,'trainRadius',sys.trainRadius, ...
        'testRadius',sys.testRadius,'successTol',sys.successTol, ...
        'escapeRadius',sys.escapeRadius,'inputScale',sys.inputScale);
end
catalog = struct2table([rows{:}]);
end
