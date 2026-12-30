function [f, P1] = ampSpectrum(x, fs, Nfft, w)
%x=The signal: acceleration in g, one value per sample, in time order
%fs = Sample rate in Hz
%Nfft=How many points the FFT uses
%f= frequency of each point in spectrum
%P1 = amplitude at each frequency, 0 Hz to Nyquist only, scaled so a sine shows up as its true amplitude A

   x = x(:) - mean(x);            % column vector, mean removed
    L = length(x);                 % number of REAL samples
    if nargin < 3 || isempty(Nfft)
        Nfft = L;
    end
    if nargin < 4 || isempty(w)
        w = ones(L, 1);            % rectangular = no window
    end

    Y  = fft(x .* w(:), Nfft);
    P2 = abs(Y) / sum(w);          % window-corrected scaling
    P1 = P2(1:Nfft/2 + 1);
    P1(2:end-1) = 2 * P1(2:end-1); % fold in the negative frequencies
    f  = fs * (0:Nfft/2)' / Nfft;  % frequency of each bin, Hz
end
