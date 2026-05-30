function T = buildSummaryTable(results)
S = cellfun(@(r) r.summary, results);
T = struct2table(S);
end
