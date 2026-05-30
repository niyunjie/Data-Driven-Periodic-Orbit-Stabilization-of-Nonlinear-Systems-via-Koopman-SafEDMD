function rho = spectralRadius(A)
try
    rho = max(abs(eig(A)));
catch
    rho = Inf;
end
end
