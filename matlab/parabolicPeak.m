function fPeak = parabolicPeak(f, P, idx)
%define spectrum peak by fitting a parabola through 3 bins.
% f=Frequency of every bin from ampSpectrum
% P=Amplitude of every bin (P1 from ampSpectrum)
%inx=Index of the highest bin, found in read_burst.m
%fPeak=Estimated true peak frequency

a = P(idx - 1);
b = P(idx);
c = P(idx + 1);
p = 0.5 * (a - c) / (a - 2*b + c);   % how far is true peak from max bin
fPeak = f(idx) + p * (f(2) - f(1)); %convert bins to hz
end