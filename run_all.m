%% ELE432 - RUN ALL
%  Runs the whole project with one command:  run_all
%    1) fir_project.m           -> designs the 18 filters, results.csv, figures/
%    2) build_simulink_model.m  -> builds & simulates fir_filters.slx, PSD figures
%
%  Keep all the project files in the same folder (the current folder).

tic;
fprintf('==== Step 1/2 : FIR design with 6 windows ====\n');
fir_project;

fprintf('\n==== Step 2/2 : Simulink model ====\n');
build_simulink_model;

fprintf('\n==== ALL DONE in %.1f s ====\n', toc);
fprintf('Results : %s\n', fullfile(pwd,'results.csv'));
fprintf('Figures : %s\n', fullfile(pwd,'figures'));
fprintf('Model   : %s\n', fullfile(pwd,'fir_filters.slx'));
