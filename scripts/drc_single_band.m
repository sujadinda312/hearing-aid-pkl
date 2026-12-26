%% drc_single_band.m  Single-band feed-forward compressor: implementation and tests
%  Verifies H-04 (ratio 2:1 and 3:1 within 10%, attack <= 10 ms, release 50 to 150 ms)
%  and H-05 (output peak <= -3 dBFS, no clipped samples).
%  No lookahead is used, so algorithmic latency is 0 samples (H-01).
%
%  Level convention: RMS level in dBFS. A sine with RMS level L has
%  peak amplitude sqrt(2)*10^(L/20).
%  Attack and release are defined as the time to complete 63% of the
%  change (one time constant).
clear; clc; close all;
if ~exist('results','dir'), mkdir('results'); end

%% Parameters
fs       = 16000;          % sampling rate (requirements)
T_dB     = -30;            % threshold, dBFS RMS
tauA     = 0.005;          % attack time constant, s
tauR     = 0.100;          % release time constant, s
fTone    = 1000;           % test tone, Hz
ratios   = [2 3];          % targets from H-04
levelsIn = -45:3:-9;       % static test levels, dBFS RMS (-9 dBFS RMS = -6 dBFS peak)

lines = {};
lines{end+1} = sprintf('Single-band DRC test: fs = %d Hz, threshold = %d dBFS RMS, attack tau = %g ms, release tau = %g ms', ...
    fs, T_dB, tauA*1e3, tauR*1e3);

peakDB    = -Inf;          % highest output peak over all test signals
clipCount = 0;             % output samples with |y| >= 1

%% 1. Static curve for each ratio (steady-state tone)
outTable  = zeros(numel(levelsIn), numel(ratios));
ratioMeas = zeros(size(ratios));
ratioOK   = false(size(ratios));

figStatic = figure('Color','w','Position',[100 100 800 550]); hold on;
for ri = 1:numel(ratios)
    r = ratios(ri);
    for k = 1:numel(levelsIn)
        x = tone_at_level(levelsIn(k), fTone, fs, 2.0);
        y = drc_process(x, fs, T_dB, r, tauA, tauR);
        outTable(k,ri) = 10*log10(mean(y(end-fs+1:end).^2));   % last 1 s = steady state
        peakDB    = max(peakDB, 20*log10(max(abs(y))));
        clipCount = clipCount + sum(abs(y) >= 1);
    end
    use = levelsIn >= T_dB + 5;          % only points clearly above threshold
    p = polyfit(levelsIn(use)', outTable(use,ri), 1);
    ratioMeas(ri) = 1/p(1);
    ratioOK(ri)   = abs(ratioMeas(ri) - r) <= 0.1*r;
    lines{end+1} = sprintf('H-04 ratio %d:1: measured %.2f:1 (slope %.3f), within 10%%: %s', ...
        r, ratioMeas(ri), p(1), passStr(ratioOK(ri)));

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

%% 2. Step response for attack and release (detector does not depend on ratio; use 2:1)
nSeg = fs;                                   % 1 s per segment
xs = [tone_at_level(-40, fTone, fs, 1.0); ...
      tone_at_level(-10, fTone, fs, 1.0); ...
      tone_at_level(-40, fTone, fs, 1.0)];
[ys, gainDB, envLin] = drc_process(xs, fs, T_dB, 2, tauA, tauR);
peakDB    = max(peakDB, 20*log10(max(abs(ys))));
clipCount = clipCount + sum(abs(ys) >= 1);

Plow  = mean(envLin(nSeg/2+1 : nSeg));       % settled low level, before step up
Phigh = mean(envLin(3*nSeg/2+1 : 2*nSeg));   % settled high level, before step down

% Attack: step up at sample nSeg+1, time to reach 63% of the change
target = Plow + 0.632*(Phigh - Plow);
iA = find(envLin(nSeg+1 : 2*nSeg) >= target, 1);
attackMs = iA/fs*1e3;

% Release: step down at sample 2*nSeg+1, time to fall 63% of the change
target = Phigh - 0.632*(Phigh - Plow);
iR = find(envLin(2*nSeg+1 : 3*nSeg) <= target, 1);
releaseMs = iR/fs*1e3;

% Sanity check: steady gain reduction at -10 dBFS RMS
grHighSteady = -mean(gainDB(3*nSeg/2+1 : 2*nSeg));
grExpected   = (-10 - T_dB)*(1 - 1/2);

attackOK  = attackMs <= 10;
releaseOK = releaseMs >= 50 && releaseMs <= 150;
grOK      = abs(grHighSteady - grExpected) <= 0.5;

lines{end+1} = sprintf('H-04 attack (63%% of step): %.2f ms, target <= 10 ms: %s', ...
    attackMs, passStr(attackOK));
lines{end+1} = sprintf('H-04 release (63%% of decay): %.1f ms, target 50 to 150 ms: %s', ...
    releaseMs, passStr(releaseOK));
lines{end+1} = sprintf('Check: steady gain reduction at -10 dBFS = %.2f dB (expected %.2f dB): %s', ...
    grHighSteady, grExpected, passStr(grOK));

% Step response figure
t = (0:numel(xs)-1)'/fs;
figStep = figure('Color','w','Position',[100 100 900 600]);
subplot(2,1,1);
plot(t, 10*log10(envLin), 'LineWidth', 1.2); grid on; box on;
ylabel('Detector level (dBFS RMS)', 'FontSize', 11);
title('Step response, ratio 2:1', 'FontSize', 12);
subplot(2,1,2);
plot(t, -gainDB, 'LineWidth', 1.2); grid on; box on;
ylabel('Gain reduction (dB)', 'FontSize', 11);
xlabel('Time (s)', 'FontSize', 11);
exportgraphics(figStep, fullfile('results','drc_single_band_step.png'), 'Resolution', 300);

%% 3. H-05 and H-01
peakOK = peakDB <= -3;
clipOK = clipCount == 0;
lines{end+1} = sprintf('H-05 output peak = %.2f dBFS, target <= -3 dBFS: %s', peakDB, passStr(peakOK));
lines{end+1} = sprintf('H-05 clipped samples = %d, target 0: %s', clipCount, passStr(clipOK));
lines{end+1} = 'H-01 algorithmic latency = 0 samples (no lookahead)';

allPass = all(ratioOK) && attackOK && releaseOK && grOK && peakOK && clipOK;
lines{end+1} = sprintf('Overall: %s', passStr(allPass));

fprintf('%s\n', lines{:});
fid = fopen(fullfile('results','drc_single_band_summary.txt'), 'w');
fprintf(fid, '%s\n', lines{:});
fclose(fid);

%% 4. Ready-to-paste text for the Bukti column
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
    'Output peak %.2f dBFS (target <= -3 dBFS), %d clipped samples. Latency 0 samples. ', ...
    '%s ', ...
    'Results: results/drc_single_band_static.png, results/drc_single_band_step.png, ', ...
    'results/drc_single_band_summary.txt.'], ...
    ratioMeas(1), ratioMeas(2), attackMs, releaseMs, peakDB, clipCount, status);
fid = fopen(fullfile('results','drc_single_band_bukti.txt'), 'w');
fprintf(fid, '%s\n', bukti);
fclose(fid);
fprintf('\nBukti text:\n%s\n', bukti);

%% Local functions
function [y, gainDB, env] = drc_process(x, fs, T_dB, R, tauA, tauR)
% Feed-forward compressor: power detector with attack/release smoothing,
% static gain computer with ratio R above threshold T_dB (dB RMS).
aA = exp(-1/(tauA*fs));
aR = exp(-1/(tauR*fs));
N  = numel(x);
y  = zeros(N,1);
gainDB = zeros(N,1);
env = zeros(N,1);
e = 0;
for n = 1:N
    p = x(n)^2;
    if p > e, a = aA; else, a = aR; end
    e = a*e + (1-a)*p;
    env(n) = e;
    levelDB = 10*log10(max(e, 1e-12));
    over = max(levelDB - T_dB, 0);
    gr = over*(1 - 1/R);
    gainDB(n) = -gr;
    y(n) = x(n) * 10^(-gr/20);
end
end

function x = tone_at_level(L_dB, f, fs, dur)
% Sine with RMS level L_dB (dBFS)
amp = sqrt(2)*10^(L_dB/20);
t = (0:round(dur*fs)-1)'/fs;
x = amp*sin(2*pi*f*t);
end

function s = passStr(ok)
if ok, s = 'PASS'; else, s = 'FAIL'; end
end