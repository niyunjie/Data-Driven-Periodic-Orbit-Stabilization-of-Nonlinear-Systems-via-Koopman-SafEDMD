function run_tests()
%RUN_TESTS Run the MATLAB tests from any current working directory.
root = fileparts(mfilename('fullpath'));
results = runtests(fullfile(root,'tests'));
assert(~isempty(results),'cycle:MissingTests','No MATLAB tests found.');
assertSuccess(results);
fprintf('All checks passed.\n');
end
