%% ELE432 - Final Project : FIR Filter Design using the Window Method
%  Designs LPF, HPF and BPF with six windows:
%  Rectangular, Bartlett, Hamming, Hann, Blackman and Kaiser (beta = 5)
%  and computes, for every window/filter:
%    - peak side-lobe level of the window   (dB, relative to main lobe)
%    - main-lobe width of the window        (null-to-null, rad/sample and Hz)
%    - peak side lobe of the designed filter in the stop band (dB)
%  All figures are saved in the folder "figures" and all numbers in results.csv
%
%  Requires: Signal Processing Toolbox (fir1, freqz, window functions)

clear; clc; close all;
figDir = fullfile(pwd, 'figures');          % absolute path (needed in MATLAB Online)
if ~exist(figDir,'dir'), mkdir(figDir); end

%% Specifications
spec(1) = struct('name','LPF','type','low',     'N',50, 'Fs',48000,'Fc',10800);
spec(2) = struct('name','HPF','type','high',    'N',50, 'Fs',48000,'Fc',10800);
spec(3) = struct('name','BPF','type','bandpass','N',200,'Fs',1200, 'Fc',[200 400]);

winNames = {'Rectangular','Bartlett','Hamming','Hann','Blackman','Kaiser'};
kaiserBeta = 5;
nfft = 8192;

Results = table();          % collects every result row
coeffs  = struct();         % coefficients (used later by the Simulink model)

for s = 1:numel(spec)
    S  = spec(s);
    L  = S.N + 1;                       % filter length (taps)
    Wn = S.Fc / (S.Fs/2);               % normalized cut-off (1 = Nyquist)

    figAll  = figure('Name',[S.name ' - all windows'],'Position',[100 100 900 500]);
    figGrid = figure('Name',[S.name ' - each window'],'Position',[100 100 1300 700]);
    figImp  = figure('Name',[S.name ' - impulse responses'],'Position',[100 100 1300 700]);

    for k = 1:numel(winNames)
        w = makeWindow(winNames{k}, L, kaiserBeta);

        % ---- filter design (window method) ----
        h = fir1(S.N, Wn, S.type, w);
        coeffs.(S.name).(winNames{k}) = h;

        [H, f] = freqz(h, 1, nfft, S.Fs);
        HdB = 20*log10(abs(H) + eps);

        % ---- window spectrum analysis ----
        [psl, mlRad] = windowLobes(w);
        mlHz = mlRad/(2*pi) * S.Fs;

        % ---- peak side lobe of the filter in the stop band ----
        fsl = filterSidelobe(HdB, f, S);

        Results = [Results; table(string(S.name), string(winNames{k}), S.N, ...
                   psl, mlRad/pi, mlHz, fsl, ...
                   'VariableNames',{'Filter','Window','Order', ...
                   'WindowPeakSidelobe_dB','MainLobeWidth_xPi','MainLobeWidth_Hz', ...
                   'FilterPeakStopbandSidelobe_dB'})]; %#ok<AGROW>

        % ---- plots ----
        figure(figAll);  plot(f, HdB, 'LineWidth',1); hold on;

        figure(figGrid); subplot(2,3,k);
        plot(f, HdB); grid on; ylim([-120 10]);
        title(sprintf('%s - %s', S.name, winNames{k}));
        xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');

        figure(figImp);  subplot(2,3,k);
        stem(0:S.N, h, 'filled', 'MarkerSize',3); grid on;
        title(sprintf('h(n) - %s', winNames{k})); xlabel('n');
    end

    figure(figAll); grid on; ylim([-120 10]);
    legend(winNames,'Location','southwest');
    title(sprintf('%s magnitude response, order %d (all windows)', S.name, S.N));
    xlabel('Frequency (Hz)'); ylabel('Magnitude (dB)');

    exportgraphics(figAll, fullfile(figDir,[S.name '_all.png']), 'Resolution', 150);
    exportgraphics(figGrid, fullfile(figDir,[S.name '_grid.png']), 'Resolution', 150);
    exportgraphics(figImp, fullfile(figDir,[S.name '_impulse.png']), 'Resolution', 150);
end

%% Window shapes and spectra (length 51)
figW = figure('Name','Windows','Position',[100 100 1200 450]);
for k = 1:numel(winNames)
    w = makeWindow(winNames{k}, 51, kaiserBeta);
    W = abs(fft(w, nfft)); W = W/max(W);
    subplot(1,2,1); plot(0:50, w, 'LineWidth',1); hold on;
    subplot(1,2,2); plot((0:nfft/2-1)/(nfft/2), 20*log10(W(1:nfft/2)+eps)); hold on;
end
subplot(1,2,1); grid on; title('Window shapes (N = 51)'); xlabel('n'); legend(winNames);
subplot(1,2,2); grid on; ylim([-120 5]); title('Window spectra (N = 51)');
xlabel('\omega/\pi'); ylabel('dB'); legend(winNames);
exportgraphics(figW, fullfile(figDir,'windows.png'), 'Resolution', 150);

%% Show and save results
disp(Results);
writetable(Results, fullfile(pwd,'results.csv'));
save(fullfile(pwd,'fir_coeffs.mat'), 'coeffs', 'spec', 'winNames');
fprintf('\nDone. Figures in ./figures, numbers in results.csv\n');


%% ======================= local functions =======================
function w = makeWindow(name, L, beta)
    switch name
        case 'Rectangular', w = rectwin(L);
        case 'Bartlett',    w = bartlett(L);
        case 'Hamming',     w = hamming(L);
        case 'Hann',        w = hann(L);
        case 'Blackman',    w = blackman(L);
        case 'Kaiser',      w = kaiser(L, beta);
    end
end

function [psl, mainLobeWidth] = windowLobes(w)
    % peak side-lobe level (dB) and null-to-null main-lobe width (rad/sample)
    M = 2^16;
    W = abs(fft(w, M)); W = W / W(1);
    i = 2;                                      % walk down the main lobe
    while i < M/2 && ~(W(i) <= W(i-1) && W(i) <= W(i+1))
        i = i + 1;
    end
    firstNull     = 2*pi*(i-1)/M;
    mainLobeWidth = 2*firstNull;
    psl = 20*log10(max(W(i:M/2)));
end

function fsl = filterSidelobe(HdB, f, S)
    % highest side lobe in the stop band (after the first null past the cut-off)
    switch S.type
        case 'low',      seg = HdB(f > S.Fc);
        case 'high',     seg = flipud(HdB(f < S.Fc));
        case 'bandpass', seg = HdB(f > S.Fc(2));
    end
    j = 2;
    while j < numel(seg) && ~(seg(j) <= seg(j-1) && seg(j) <= seg(j+1))
        j = j + 1;
    end
    fsl = max(seg(j:end));
end
