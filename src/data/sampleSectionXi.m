function xi = sampleSectionXi(q, radius, n)
%SAMPLESECTIONXI Uniform samples in a 1D interval or 2D disk.

if q == 1
    xi = (2 * rand(1, n) - 1) * radius;
else
    theta = 2*pi*rand(1, n);
    rr = radius * sqrt(rand(1, n));
    xi = [rr .* cos(theta); rr .* sin(theta)];
end
end
