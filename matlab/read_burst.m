%settings
port = "COM6";            
gPerCount = 0.0039;       
label = "E_tap05";    
Nfft = 8192;              %zero-padded FFT length
cmd = "r";



%open port and read burst
s = serialport(port, 115200);
configureTerminator(s, "LF");  
s.Timeout = 30;
pause(2);  
flush(s);       
fExpected = 117.3;

writeline(s, cmd);      %get one burst

line = "";
for k = 1:30
    raw = readline(s);
    if isempty(raw)                               % readline timed out
        error("Timed out waiting for the Feather. Tap within 20 s after ARMED appears.");
    end
    line = strtrim(raw);
    if line == "START"
        break
    end
    disp(line)                                    % shows RETRIES, BASELINE, ARMED, TRIG
    if startsWith(line, "TIMEOUT")
        error("No tap detected. Run read_burst again and tap after ARMED.");
    end
end

% read N and FS
parts = split(strtrim(readline(s)), ',');
N = str2double(parts(2));
parts = split(strtrim(readline(s)), ',');
fs = str2double(parts(2));
counts = zeros(N, 1);                              % make room for N values
for k = 1:N
    counts(k) = str2double(strtrim(readline(s)));  % one line -> one number
end




last = strtrim(readline(s));
if last ~= 'END' || any(isnan(counts))
    error('Burst corrupted, record another');
end
% release port
clear s;


%convert, save, analyze
x = counts * gPerCount;            
t = (0:N-1)' / fs;                  % time axis from the measured rate

dataFolder = fullfile(fileparts(mfilename("fullpath")), "..", "test-data");
if ~isfolder(dataFolder)
    mkdir(dataFolder);
end
stamp    = string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
fileName = fullfile(dataFolder, label + "_" + stamp + ".csv");
writematrix([t x], fileName);
fprintf("Saved %s\n", fileName);

%Spectrum and mode 1
fprintf("Mean of x = %.3f g (removed inside ampSpectrum)\n", mean(x));
[f, P1] = ampSpectrum(x, fs, Nfft);

band   = find(f >= 30 & f <= 80);   % mode 1 search window
[~, k] = max(P1(band));
idx    = band(k);
f1     = parabolicPeak(f, P1, idx);

fprintf("f1 = %.2f Hz  (highest bin %.2f Hz, peak height %.3f)\n", f1, f(idx), P1(idx));
if startsWith(label, "fake")
    fprintf("Error vs %.1f Hz: %+.3f%%\n", fExpected, (f1 - fExpected) / fExpected * 100);
end

%Plots
figure;
subplot(2, 1, 1);
plot(t, x);
xlabel("Time (s)"); ylabel("Acceleration (g)");
title("Burst: " + label, "Interpreter", "none");
grid on;

subplot(2, 1, 2);
plot(f, P1);
xline(f1, "--", sprintf("f_1 = %.2f Hz", f1));
xlim([0 fs/2]);
xlabel("Frequency (Hz)"); ylabel("|P1(f)| (g)");
title("Single-sided amplitude spectrum");
grid on;