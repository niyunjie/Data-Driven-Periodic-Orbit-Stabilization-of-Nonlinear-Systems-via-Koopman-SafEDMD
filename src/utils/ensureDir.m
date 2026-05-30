function ensureDir(pathName)
if ~exist(pathName, 'dir')
    mkdir(pathName);
end
end
