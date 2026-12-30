function run(script)
%RUN Run the entire periodic-orbit study from the project root.
% With a filename, preserve the usual run('path/to/script.m') workflow.
if nargin
    if isstring(script) && isscalar(script), script = char(script); end
    if isempty(script), return; end
    assert(ischar(script) && isrow(script),'cycle:ScriptName','Expected one script filename.');
    [folder,name,ext] = fileparts(script);
    assert(isvarname(name) && any(strcmpi(ext,{'','.m','.p'})), ...
        'cycle:ScriptName','Invalid MATLAB script filename.');
    if ~isempty(folder)
        original = pwd;
        cd(folder);
        pwdAtEntry = pwd;
        restoreDir = onCleanup(@() restoreFolder(original,pwdAtEntry));
    end
    resolved = which(name);
    [location,~,suffix] = fileparts(resolved);
    assert(~isempty(location) && (isempty(folder) || strcmpi(location,pwd)) && ...
        any(strcmpi(suffix,{'.m','.p'})) && (~strcmpi(ext,'.p') || strcmpi(suffix,'.p')), ...
        'cycle:ScriptMissing','Cannot locate script %s.',script);
    evalin('caller',[name ';']);
    return
end

root = fileparts(mfilename('fullpath'));
oldPath = path;
state = rng;
restorePath = onCleanup(@() path(oldPath));
restoreRng = onCleanup(@() rng(state));
addpath(genpath(fullfile(root,'src')));
out = fullfile(root,'output');
ensureDir(out);
started = tic;
status = fullfile(out,'status.txt');
progress(status,'1/6  Tests and Hopf example');
tests = runtests(fullfile(root,'tests'));
assert(~isempty(tests),'cycle:MissingTests','No MATLAB tests found.');
assertSuccess(tests);
hopfDemo(root);

progress(status,'2/6  Target checks and matched comparisons');
cfg = defaultConfig('rich',root);
[systems,catalog] = makeCatalog(cfg);
folder = fullfile(out,'comparison');
ensureDir(folder);
writetable(catalog,fullfile(folder,'catalog.csv'));
checkCandidate(cfg,folder);
[pool,release] = studyPool(); %#ok<ASGLU>
[summary,trials] = pairedBatch(systems,cfg,pool);
comparisonReport(summary,trials,catalog,folder);
clear trials

progress(status,'3/6  Dictionary, gain and radius sweeps across the catalog');
[rich,changed] = screenBatch(systems,cfg,pool);
screenFigures(rich,changed,cfg);

progress(status,'4/6  Small and large budgets on the three reference cases');
for mode = {'quick','full'}
    settings = defaultConfig(mode{1},root);
    [results,changed] = screenBatch(makeCatalog(settings),settings,pool);
    screenFigures(results,changed,settings);
end

progress(status,'5/6  Dictionaries, basin grids, saturation and measurement noise');
supplementBatch(rich,cfg,pool);
progress(status,'6/6  Repeated training-size and training-noise studies');
sensitivityBatch(rich,cfg,pool);
progress(status,sprintf('COMPLETE  %d systems | %d comparison rows | %.1f minutes', ...
    height(catalog),height(summary),toc(started)/60));
fprintf('Results: %s\n',out);
end

function restoreFolder(original,entered)
if strcmp(pwd,entered), cd(original); end
end

function progress(file,message)
fprintf('\n%s\n',message);
fid = fopen(file,'wt');
assert(fid>=0,'cycle:StatusFile','Cannot update %s.',file);
cleanup = onCleanup(@() fclose(fid));
fprintf(fid,'%s\n%s\n',string(datetime('now')),message);
end

function checkCandidate(cfg,folder)
% An unsuccessful search for an extra target cannot invalidate the catalog.
name = "thomas_upo";
status = "valid_candidate";
defect = NaN;
try
    sys = makeSystem(char(name),cfg);
    defect = sys.targetDefect;
catch err
    if ~ismember(string(err.identifier),["cycle:NoPeriodicPoint","cycle:NoCrossings","cycle:InvalidTarget"])
        rethrow(err)
    end
    status = string(err.identifier);
end
fprintf('Separate diagnostic | %s | %s\n',name,status);
writetable(table(name,status,defect),fullfile(folder,'candidate.csv'));
end
