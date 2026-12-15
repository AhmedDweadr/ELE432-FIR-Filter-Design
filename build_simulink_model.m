%% ELE432 - builds the Simulink model "fir_filters.slx"
%  For each filter (LPF, HPF, BPF):
%     white-noise source -> 6 Discrete FIR Filter blocks (one per window) -> To Workspace
%  plus one "Digital Filter Design" block per filter (DSP System Toolbox)
%  that you open and configure by hand for the screenshots (see README.md).
%  After the simulation the output spectra are plotted (Welch PSD).
%
%  Run fir_project.m first (it creates fir_coeffs.mat).

clear; close all;
load('fir_coeffs.mat','coeffs','spec','winNames');

mdl = 'fir_filters';
if bdIsLoaded(mdl), close_system(mdl,0); end
% If the model already exists it is reused, so the settings made by hand in the
% Digital Filter Design blocks are kept. Delete fir_filters.slx to rebuild it.
rebuild = ~exist([mdl '.slx'],'file');
if ~rebuild
    open_system(mdl);
    fprintf('Using existing %s.slx (delete it to rebuild from scratch)\n', mdl);
else
new_system(mdl); open_system(mdl);
set_param(mdl,'StopTime','2','SolverType','Fixed-step','Solver','FixedStepDiscrete');

hasDSP = ~isempty(ver('dsp'));
y0 = 30;
for s = 1:numel(spec)
    S  = spec(s);
    Ts = 1/S.Fs;
    src = sprintf('%s_Noise', S.name);
    add_block('simulink/Sources/Random Number', [mdl '/' src], ...
        'Variance','1','SampleTime',num2str(Ts,'%.12g'), ...
        'Position',[30 y0+120 90 y0+160]);

    for k = 1:numel(winNames)
        blk = sprintf('%s_%s', S.name, winNames{k});
        yk  = y0 + (k-1)*50;
        add_block('simulink/Discrete/Discrete FIR Filter', [mdl '/' blk], ...
            'Coefficients', mat2str(coeffs.(S.name).(winNames{k}), 10), ...
            'Position',[200 yk 300 yk+35]);
        add_block('simulink/Sinks/To Workspace', [mdl '/out_' blk], ...
            'VariableName',['y_' blk],'SaveFormat','Array', ...
            'Position',[380 yk 460 yk+35]);
        add_line(mdl, [src '/1'], [blk '/1'], 'autorouting','on');
        add_line(mdl, [blk '/1'], ['out_' blk '/1'], 'autorouting','on');
    end

    if hasDSP   % the block required by the project statement
      try
        dfd = sprintf('%s_DigitalFilterDesign', S.name);
        add_block('dspfdesign/Digital Filter Design', [mdl '/' dfd], ...
            'Position',[200 y0+310 300 y0+350]);
        add_line(mdl, [src '/1'], [dfd '/1'], 'autorouting','on');
        add_block('simulink/Sinks/Terminator', [mdl '/term_' S.name], ...
            'Position',[380 y0+315 400 y0+345]);
        add_line(mdl, [dfd '/1'], ['term_' S.name '/1'], 'autorouting','on');
      catch err
        warning('Could not add Digital Filter Design block: %s', err.message);
      end
    end

    y0 = y0 + 420;
end
save_system(mdl);
end
out = sim(mdl);

%% Spectra of the simulated outputs
for s = 1:numel(spec)
    S = spec(s);
    figure('Name',[S.name ' - Simulink output spectra'],'Position',[100 100 900 500]);
    for k = 1:numel(winNames)
        y = out.get(sprintf('y_%s_%s', S.name, winNames{k}));
        [P, f] = pwelch(y(:), 1024, 512, 1024, S.Fs);
        plot(f, 10*log10(P), 'LineWidth',1); hold on;
    end
    grid on; legend(winNames,'Location','southwest');
    title([S.name ' : PSD of Simulink output (white-noise input)']);
    xlabel('Frequency (Hz)'); ylabel('PSD (dB/Hz)');
    exportgraphics(gcf, fullfile(pwd,'figures',[S.name '_simulink_psd.png']), 'Resolution', 150);
end
fprintf('Model %s.slx built and simulated.\n', mdl);
