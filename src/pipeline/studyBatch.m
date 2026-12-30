function [out,pending] = studyBatch(folder,stamp,jobs,compute,pool)
%STUDYBATCH One checkpoint per independent job. Only the client writes files.
ensureDir(folder);
[~,label] = fileparts(folder);
meta = fullfile(folder,'manifest.mat');
previous = readCheckpoint(meta);
if isstruct(previous) && isfield(previous,'stamp') && sameInputs(previous.stamp,stamp) ...
        && isfield(previous,'id')
    id = previous.id;
else
    [~,id] = fileparts(tempname);
    writeCheckpoint(meta,struct('stamp',stamp,'id',id));
end
n = numel(jobs);
out = cell(1,n);
paths = cell(1,n);
keys = cellfun(@(x) x.name,jobs,'UniformOutput',false);
assert(numel(unique(keys))==n,'cycle:DuplicateJob','Duplicate job name.');
for i=1:n
    paths{i} = fullfile(folder,[keys{i} '.mat']);
    old = readCheckpoint(paths{i});
    if isstruct(old) && isfield(old,'id') && strcmp(old.id,id) && ...
            isfield(old,'name') && strcmp(old.name,keys{i}) && isfield(old,'data')
        out{i} = old.data;
    end
end
pending = find(cellfun(@isempty,out));
done = n-numel(pending);
fprintf('%s | reused %d/%d checkpoints\n',label,done,n);
if isempty(pending), return; end
if isempty(pool)
    for i=pending
        record(i,compute(jobs{i}));
    end
else
    % Bound queue memory even for hundreds of independent training refits.
    count = min(2*pool.NumWorkers,numel(pending));
    active = pending(1:count);
    tasks = parallel.FevalFuture.empty;
    guards = cell(1,count);
    for j=1:count
        f = parfeval(pool,compute,1,jobs{active(j)});
        guards{j} = onCleanup(@() cancel(f));
        tasks(j) = f;
    end
    while ~isempty(tasks)
        try
            [j,value] = fetchNext(tasks);
        catch err
            failed = find(arrayfun(@(f) ~isempty(f.Error),tasks),1);
            if ~isempty(failed)
                fprintf(2,'Failed %s | %s\n',label,keys{active(failed)});
            end
            rethrow(err);
        end
        record(active(j),value);
        if count<numel(pending)
            count = count+1;
            active(j) = pending(count);
            f = parfeval(pool,compute,1,jobs{active(j)});
            guards{j} = onCleanup(@() cancel(f));
            tasks(j) = f;
        else
            active(j) = [];
            tasks(j) = [];
            guards(j) = [];
        end
    end
end

    function record(index,value)
        item = struct('id',id,'name',keys{index},'data',value);
        writeCheckpoint(paths{index},item);
        out{index} = value;
        done = done+1;
        fprintf('%s | %d/%d | %s\n',label,done,n,keys{index});
    end
end

function tf = sameInputs(a,b)
% Moving a study to a different folder leaves the numerical inputs unchanged.
if isstruct(a) && isstruct(b) && isfield(a,'cfg') && isfield(b,'cfg')
    for key = {'rootDir','outputRoot','outputDir','figureDir'}
        if isfield(a.cfg,key{1}) && isfield(b.cfg,key{1})
            a.cfg = rmfield(a.cfg,key{1});
            b.cfg = rmfield(b.cfg,key{1});
        end
    end
end
tf = isequaln(a,b);
end

function data = readCheckpoint(file)
data = [];
if ~isfile(file), return; end
try
    value = load(file,'item');
    data = value.item;
catch
    warning('cycle:BadCheckpoint','Recomputing unreadable checkpoint %s.',file);
end
end

function writeCheckpoint(file,item)
tmp = [tempname(fileparts(file)) '.mat'];
save(tmp,'item','-v7');
movefile(tmp,file,'f');
end
