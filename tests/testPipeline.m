function tests = testPipeline
%TESTPIPELINE Protect the single launcher and resume behavior.
tests = functiontests(localfunctions);
end

function setupOnce(tc)
root = fileparts(fileparts(mfilename('fullpath')));
tc.addTeardown(@path,path);
tc.addTeardown(@rng,rng);
addpath(root,genpath(fullfile(root,'src')));
tc.TestData.root = root;
end

function testCatalogAndPanels(tc)
cfg = defaultConfig('rich',tc.TestData.root);
plan = supplementPlan();
tc.verifyEqual(numel(unique(cfg.systemNames)),28);
panels = [plan.systems,plan.saturation,plan.grids(:,1)'];
tc.verifyTrue(all(ismember(panels,cfg.systemNames)));
tc.verifyFalse(ismember('thomas_upo',cfg.systemNames));
tc.verifyEqual(numel(dir(fullfile(tc.TestData.root,'*.m'))),1);
end

function testCheckpointReuseAndInvalidation(tc)
folder = temporaryFolder(tc);
jobs = {struct('name','alpha'),struct('name','beta')};
stamp = struct('cfg',struct('seed',10,'rootDir','old'));
calc = @(s) struct('key',s.name);
[original,pending] = studyBatch(folder,stamp,jobs,calc,[]);
tc.verifyEqual(pending,1:2);
stamp.cfg.rootDir = 'moved';
[loaded,pending] = studyBatch(folder,stamp,jobs,@(~) error('Unexpected refit'),[]);
tc.verifyEmpty(pending);
tc.verifyEqual(loaded,original);
delete(fullfile(folder,'beta.mat'));
[~,pending] = studyBatch(folder,stamp,jobs,calc,[]);
tc.verifyEqual(pending,2);
stamp.cfg.seed = 11;
[~,pending] = studyBatch(folder,stamp,jobs,calc,[]);
tc.verifyEqual(pending,1:2);
tc.verifyError(@() studyBatch(folder,stamp,jobs([1,1]),calc,[]),'cycle:DuplicateJob');
end

function testScriptCompatibility(tc)
folder = temporaryFolder(tc);
file = fullfile(folder,'exampleScript.m');
fid = fopen(file,'wt');
fprintf(fid,'scriptValue = 71;\n');
fclose(fid);
start = pwd;
scriptValue = 0;
run(file);
tc.verifyEqual(scriptValue,71);
tc.verifyEqual(pwd,start);
tc.verifyError(@() run(fullfile(folder,'missingScript.m')),'cycle:ScriptMissing');
tc.verifyEqual(pwd,start);
end

function folder = temporaryFolder(tc)
folder = tempname;
mkdir(folder);
tc.addTeardown(@rmdir,folder,'s');
end
