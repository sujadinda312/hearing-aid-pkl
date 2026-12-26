%% drc_single_band.m  Single-band feed-forward compressor: implementation and tests
%  Self-contained: no helper files. Run from the repo root.
%  H-04: ratio 2:1 and 3:1 within 10%, attack <= 10 ms, release 50 to 150 ms.
%  H-05: output peak <= -3 dBFS, no clipped samples.
%  H-01: latency 0 samples (no lookahead).
%
%  Level convention: RMS in dBFS. A sine with RMS level L has peak sqrt(2)*10^(L/20).
%  Attack and release are the time to complete 63% of the change.

clear; clc; close all;
if ~exist('results','dir'), mkdir('results'); end

%% Parameters
fs       = 16000;           % sampling rate (requirements)
T_dB     = -30;             % threshold, dBFS RMS
tauA     = 0.005;           % attack time constant, s
tauR     = 0.100;           % release time constant, s
fTone    = 1000;            % test tone, Hz
ratios   = [2 3];           % targets from H-04
levelsIn = -45:3:-9;        % static test levels, dBFS RMS
L8       = 8;               % detector averaging, samples (one period of 2 kHz)
aA       = exp(-1/(tauA*fs));
aR       = exp(-1/(tauR*fs));
passStr  = {'FAIL','PASS'};
mkTone   = @(Ldb, dur) sqrt(2)*10^(Ldb/20)*sin(2*pi*fTone*(0:round(dur*fs)-1)'/fs);

%% Build test runs: static tones for each ratio and level, then one step signal (ratio 2)
runs = {};
for r = ratios
    for Ldb = levelsIn
        runs(end+1,:) = {r, mkTone(Ldb, 2.0)};
    end
end
runs(end+1,:) = {2, [mkTone(-40,1.0); mkTone(-10,1.0); mkTone(-40,1.0)]};
nRuns   = size(runs,1);
nStatic = nRuns - 1;

outTable  = zeros(numel(levelsIn), numel(ratios));
peakDB    = -Inf;
clipCount = 0;
gainStep  = [];
envStep   = [];

%% Process each run (compressor written inline)
for k = 1:nRuns
    r = runs{k,1};
    x = runs{k,2};
    N = numel(x);
    y      = zeros(N,1);
    gainDB = zeros(N,1);
    env    = zeros(N,1);
    p = filter(ones(1,L8)/L8, 1, x.^2);
    e = 0;
    for n = 1:N
        if p(n) > e, a = aA; else, a = aR; end
        e = a*e + (1-a)*p(n);
        env(n) = e;
        over = max(10*log10(max(e,1e-12)) - T_dB, 0);
        gr = over*(1 - 1/r);
        gainDB(n) = -gr;
        y(n) = x(n)*10^(-gr/20);
    end
    peakDB    = max(peakDB, 20*log10(max(abs(y))));
    clipCount = clipCount + sum(abs(y) >= 1);

    if k <= nStatic
        ri = find(ratios == r);
        li = mod(k-1, numel(levelsIn)) + 1;
        outTable(li, ri) = 10*log10(mean(y(end-fs+1:end).^2));  % last 1 s = steady state
    else
        gainStep = gainDB;
        envStep  = env;
    end
end

lines = {};
lines{end+1} = sprintf(['Single-band DRC test: fs = %d Hz, threshold = %d dBFS RMS, ', ...
    'attack tau = %g ms, release tau = %g ms'], fs, T_dB, tauA*1e3, tauR*1e3);

%% 1. Static curve and ratio check (H-04)
ratioMeas = zeros(size(ratios));
ratioOK   = false(size(ratios));
figStatic = figure('Color','w','Position',[100 100 800 550]); hold on;
for ri = 1:numel(ratios)
    r   = ratios(ri);
    use = levelsIn >= T_dB + 5;                 % only points clearly above threshold
    pf  = polyfit(levelsIn(use)', outTable(use,ri), 1);
    ratioMeas(ri) = 1/pf(1);
    ratioOK(ri)   = abs(ratioMeas(ri) - r) <= 0.1*r;
    lines{end+1} = sprintf('H-04 ratio %d:1: measured %.2f:1 (slope %.3f), within 10%%: %s', ...
        r, ratioMeas(ri), pf(1), passStr{ratioOK(ri)+1});

    ideal = levelsIn;
    above = levelsIn >= T_dB;
    ideal(above) = T_dB + (levelsIn(above) - T_dB)/r;
    plot(levelsIn, outTable(:,ri), 'o-', 'LineWidth', 1.4, ...
        'DisplayName', sprintf('Measured %d:1', r));
    plot(levelsIn, ideal, '--', 'LineWidth', 1.0, ...
        'DisplayName', sprintf('Ideal %d:1', r));
end
grid on; box on;
xlabel('Input level (dBFS RMS)', 'FontSize', 12);
ylabel('Output level (dBFS RMS)', 'FontSize', 12);
title('Single-band DRC static curve', 'FontSize', 13);
legend('Location','northwest');
exportgraphics(figStatic, fullfile('results','drc_single_band_static.png'), 'Resolution', 300);

%% 2. Attack, release, and steady gain reduction (H-04)
nSeg   = fs;                                    % 1 s per segment
envLin = envStep;
Plow   = mean(envLin(nSeg/2+1 : nSeg));         % settled low level
Phigh  = mean(envLin(3*nSeg/2+1 : 2*nSeg));     % settled high level

target   = Plow + 0.632*(Phigh - Plow);         % attack: step up at nSeg+1
iA       = find(envLin(nSeg+1 : 2*nSeg) >= target, 1);
attackMs = iA/fs*1e3;

target    = Phigh - 0.632*(Phigh - Plow);       % release: step down at 2*nSeg+1
iR        = find(envLin(2*nSeg+1 : 3*nSeg) <= target, 1);
releaseMs = iR/fs*1e3;

grHigh = -mean(gainStep(3*nSeg/2+1 : 2*nSeg));  % expected 10 dB at -10 dBFS, ratio 2:1
grExp  = (-10 - T_dB)*(1 - 1/2);

attackOK  = attackMs <= 10;
releaseOK = releaseMs >= 50 && releaseMs <= 150;
grOK      = abs(grHigh - grExp) <= 0.5;

lines{end+1} = sprintf('H-04 attack (63%% of step): %.2f ms, target <= 10 ms: %s', ...
    attackMs, passStr{attackOK+1});
lines{end+1} = sprintf('H-04 release (63%% of decay): %.1f ms, target 50 to 150 ms: %s', ...
    releaseMs, passStr{releaseOK+1});
lines{end+1} = sprintf('Check: steady gain reduction at -10 dBFS = %.2f dB (expected %.2f dB): %s', ...
    grHigh, grExp, passStr{grOK+1});

t = (0:numel(envLin)-1)'/fs;
figStep = figure('Color','w','Position',[100 100 900 600]);
subplot(2,1,1);
plot(t, 10*log10(envLin), 'LineWidth', 1.2); grid on; box on;
ylabel('Detector level (dBFS RMS)', 'FontSize', 11);
title('Step response, ratio 2:1', 'FontSize', 12);
subplot(2,1,2);
plot(t, -gainStep, 'LineWidth', 1.2); grid on; box on;
ylabel('Gain reduction (dB)', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 11);
exportgraphics(figStep, fullfile('results','drc_single_band_step.png'), 'Resolution', 300);

%% 3. H-05 and H-01
peakOK = peakDB <= -3;
clipOK = clipCount == 0;
lines{end+1} = sprintf('H-05 output peak = %.2f dBFS, target <= -3 dBFS: %s', peakDB, passStr{peakOK+1});
lines{end+1} = sprintf('H-05 clipped samples = %d, target 0: %s', clipCount, passStr{clipOK+1});
lines{end+1} = 'H-01 algorithmic latency = 0 samples (no lookahead)';

allPass = all(ratioOK) && attackOK && releaseOK && grOK && peakOK && clipOK;
lines{end+1} = sprintf('Overall: %s', passStr{allPass+1});

fprintf('%s\n', lines{:});
fid = fopen(fullfile('results','drc_single_band_summary.txt'), 'w');
fprintf(fid, '%s\n', lines{:});
fclose(fid);

%% 4. Text for the Bukti column (generated, do not edit by hand)
if allPass
    status = 'All checks passed.';
else
    status = 'Some checks failed; see results/drc_single_band_summary.txt.';
end
bukti = sprintf(['Single-band DRC (feed-forward, power detector, no lookahead). ', ...
    'Threshold -30 dBFS RMS, attack tau 5 ms, release tau 100 ms, 1 kHz tone, fs 16 kHz. ', ...
    'Script: scripts/drc_single_band.m. ', ...
    'Ratio 2:1 measured %.2f:1, ratio 3:1 measured %.2f:1 (target within 10%%). ', ...
    'Attack %.2f ms (target <= 10 ms), release %.1f ms (target 50 to 150 ms). ', ...
    'Steady gain reduction at -10 dBFS %.2f dB (expected %.2f dB). ', ...
    'Output peak %.2f dBFS (target <= -3 dBFS), %d clipped samples. Latency 0 samples. ', ...
    '%s ', ...
    'Results: results/drc_single_band_static.png, results/drc_single_band_step.png, ', ...
    'results/drc_single_band_summary.txt.'], ...
    ratioMeas(1), ratioMeas(2), attackMs, releaseMs, grHigh, grExp, ...
    peakDB, clipCount, status);
fid = fopen(fullfile('results','drc_single_band_bukti.txt'), 'w');
fprintf(fid, '%s\n', bukti);
fclose(fid);
fprintf('\nBukti text:\n%s\n', bukti);