function [pool,release] = studyPool()
%STUDYPOOL Reuse a local thread pool or fall back to serial execution.
pool = [];
release = [];
if ~license('test','Distrib_Computing_Toolbox') || isempty(which('parpool'))
    return
end
try
    current = gcp('nocreate');
    if isempty(current)
        count = min(8,max(1,feature('numcores')-1));
        pool = parpool('Threads',count);
        release = onCleanup(@() delete(pool));
    elseif isa(current,'parallel.ThreadPool')
        pool = current;
    else
        fprintf('Existing non-thread pool left unchanged. Running serially.\n');
    end
catch err
    warning('cycle:SerialFallback','Using serial execution. %s',err.message);
    pool = [];
end
end
