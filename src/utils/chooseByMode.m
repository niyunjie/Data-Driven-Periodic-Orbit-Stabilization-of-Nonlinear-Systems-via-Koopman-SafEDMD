function value = chooseByMode(cfg, quickValue, fullValue)
if strcmpi(cfg.mode, 'quick')
    value = quickValue;
else
    value = fullValue;
end
end
