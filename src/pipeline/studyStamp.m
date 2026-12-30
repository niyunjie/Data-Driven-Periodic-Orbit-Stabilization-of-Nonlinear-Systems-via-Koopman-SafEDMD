function stamp = studyStamp(cfg,extra)
%STUDYSTAMP Invalidate saved computations when the numerical code changes.
% Figure layouts and documentation do not affect numerical results.
source = fullfile(cfg.rootDir,'src');
folders = {'systems','data','dictionaries','model','control','utils','config'};
files = extra;
for k = 1:numel(folders)
    items = dir(fullfile(source,folders{k},'*.m'));
    for j = 1:numel(items)
        files{end+1} = fullfile(folders{k},items(j).name); %#ok<AGROW>
    end
end
stamp = struct('version',version,'cfg',cfg,'files',{files});
stamp.content = cellfun(@(f) fileread(fullfile(source,f)),files,'UniformOutput',false);
end
