% Loads all saved tap CSV matching a naming pattern
% finds frequencies of modes 1-3 for each tap using FFT


clear; clc; close all;


here          = fileparts(mfilename("fullpath"));
dataFolder    = fullfile(here, "..", "test-data");
resultsFolder = fullfile(here, "..", "results");

pattern  = "E_tap*.csv";        % file pattern
runName  = "E";                 % fin id
exclude = [""];   % files to skip
Nfft     = 16384;                   % zero-padded FFT length
winType  = "exp";                   % "rect", "exp" or "hann"
tauW     = 0.5;                     % s, exponential window time constant (~T/4)
bands    = [ 30 70;                %search window for each mode
            160 240;
            280 350];
fFEA     = [48.533 181.99 317.39];     % Ansys mode estimates
promFrac = 0.01;                    % findpeaks: prominence as fraction of tallest peak
tolHz    = 5;                       % a findpeaks peak this close to a mode is "expected"

nModes = size(bands, 1);

%get files
files = dir(fullfile(dataFolder, pattern));
names = string({files.name});
skip  = ismember(names, exclude);
if any(skip)
    fprintf("Excluded by hand: %s\n", strjoin(names(skip), ", "));
end
files = files(~skip);
nTaps  = numel(files);
names  = strings(nTaps, 1);
fsAll  = nan(nTaps, 1);
fModes = nan(nTaps, nModes);

figure;
ax = axes;  hold(ax, "on");  set(ax, "YScale", "log");

%Loop over taps
for i = 1:nTaps
    names(i) = string(files(i).name);

    M  = readmatrix(fullfile(files(i).folder, files(i).name));
    t  = M(:, 1);
    x  = M(:, 2);
    N  = numel(x);
    fs = 1 / mean(diff(t));             %measured sample rate
    fsAll(i) = fs;

    %remove offset & slow linear drift 
    x = detrend(x);

    % Window 
    switch winType
        case "rect"
            w = ones(N, 1);
        case "exp"
            w = exp(-(t - t(1)) / tauW);
        case "hann"
            w = hann(N);

    end

    % FFT 
    [f, P1] = ampSpectrum(x, fs, Nfft, w);

    %Expected modes: band search, parabolic refinement 
    for m = 1:nModes
        in       = find(f >= bands(m, 1) & f <= bands(m, 2));
        [~, k]   = max(P1(in));
        idx      = in(k);
        fModes(i, m) = parabolicPeak(f, P1, idx);
    end

    %Unexpected peaks
    [~, loc] = findpeaks(P1, f, "MinPeakProminence", promFrac * max(P1), ...
                         "SortStr", "descend", "NPeaks", 8);
    loc   = loc(:);
    extra = loc(all(abs(loc - fModes(i, :)) > tolHz, 2));
    if ~isempty(extra)
        fprintf("%s: unexpected peaks at %s Hz\n", names(i), mat2str(round(extra', 1)));
    end

    %Plot spectrum 
    plot(ax, f, P1, "DisplayName", names(i));
end

%Finish the plot
fMean = mean(fModes, 1);
for m = 1:nModes
    xline(ax, fMean(m), "--", sprintf("f_%d = %.1f Hz", m, fMean(m)), ...
          "HandleVisibility", "off");
end
xlim(ax, [0 max(fsAll) / 2]);
xlabel(ax, "Frequency (Hz)");
ylabel(ax, "|P1(f)| (g)");
title(ax, runName + " taps, window = " + winType, "Interpreter", "none");
legend(ax, "Interpreter", "none", "Location", "northeast");
grid(ax, "on");

%Summaries
R = [table(names, fsAll, 'VariableNames', ["File", "fs_Hz"]), ...
     array2table(fModes, 'VariableNames', "f" + (1:nModes) + "_Hz")];
disp(R)

sd  = std(fModes, 0, 1);
pct = (fMean - fFEA) ./ fFEA * 100;
S = table(("f" + (1:nModes))', fMean', sd', fFEA', pct', ...
          'VariableNames', ["Mode", "Mean_Hz", "Std_Hz", "FEA_Hz", "Diff_pct"]);
disp(S)

if ~isfolder(resultsFolder)
    mkdir(resultsFolder);
end
base = fullfile(resultsFolder, runName + "_" + winType);
writetable(R, base + "_taps.csv");
writetable(S, base + "_summary.csv");
fprintf("Saved %s_taps.csv and %s_summary.csv\n", base, base);