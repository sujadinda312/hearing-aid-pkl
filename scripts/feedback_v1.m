%% feedback_v1.m  Model v1: mic-speaker feedback loop, no processing
clear; clc;
fs = 16000;             % sampling rate per requirements
L  = 80;                % acoustic path delay: 5 ms at 16 kHz
D  = 1;                 % device latency: 1 sample
h  = 0.5;               % acoustic path gain (flat, simplified)
N  = 4*fs;              % 4 seconds

x = zeros(N,1); x(1) = 1;          % impulse input for a clear response

G_list = 1.90:0.005:2.10;
ratio  = zeros(size(G_list));

for gi = 1:numel(G_list)
    G = G_list(gi);
    m = zeros(N,1);     % microphone signal
    s = zeros(N,1);     % speaker signal
    for n = 1:N
        fb = 0;
        if n > L, fb = h*s(n-L); end
        m(n) = x(n) + fb;
        if n > D, s(n) = G*m(n-D); end
    end
    % late/early RMS ratio: < 1 = decays, > 1 = oscillates (howling)
    ratio(gi) = rms(m(3*fs+1:end)) / max(rms(m(fs+1:2*fs)), eps);
end

idx = find(ratio > 1, 1);
if isempty(idx)
    fprintf('Sweep: no howling up to G = %.3f\n', G_list(end));
else
    Gs = G_list(max(idx-1,1));
    fprintf('Sweep: highest stable gain G = %.3f (%.2f dB)\n', Gs, 20*log10(Gs));
end
fprintf('Theory: critical gain G = 1/h = %.3f (%.2f dB)\n', 1/h, 20*log10(1/h));

if ~exist('results','dir'), mkdir('results'); end
writetable(table(G_list(:), ratio(:), 'VariableNames', {'G','ratio'}), ...
    fullfile('results','feedback_v1_sweep.csv'));

figure; semilogy(G_list, ratio, '-o'); grid on; hold on;
yline(1,'--'); xline(1/h,':');
xlabel('Gain G'); ylabel('Late/early RMS ratio (log)');
title('Model v1: stable gain limit, no processing');
saveas(gcf, fullfile('results','feedback_v1_sweep.png'));