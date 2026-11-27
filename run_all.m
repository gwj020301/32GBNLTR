function run_all(mode, dataRoot, outRoot)
%RUN_ALL  Run the four settings used in the manuscript and summarise them.
%
%   run_all                 % paper settings, all four settings, one after another
%   run_all('fast')         % quick pass (2 x 100 instead of 4 x 200)
%
%   Writes results/<setting>/{NLTR.mat,metrics.csv} for each setting and a
%   combined results/summary.csv with one row per setting.
%
%   Expected wall time on a 16-core / 32 GB machine, paper settings:
%     WDC_C1, WDC_C4        ~30-40 min each
%     HongHu_C1, HongHu_C4  ~6-8 h each
%   Run it overnight if you need the HongHu results.

    if nargin < 1 || isempty(mode), mode = 'paper'; end
    root = fileparts(mfilename('fullpath'));
    if nargin < 2 || isempty(dataRoot), dataRoot = fullfile(root,'data');    end
    if nargin < 3 || isempty(outRoot),  outRoot  = fullfile(root,'results'); end

    sets = {'WDC_C1','WDC_C4','HongHu_C1','HongHu_C4'};
    t0 = tic;
    for i = 1:numel(sets)
        fprintf('\n########## %d/%d : %s ##########\n', i, numel(sets), sets{i});
        try
            run_nltr_baseline(sets{i}, mode, dataRoot, outRoot);
        catch ME
            warning('run_all:failed', '%s failed: %s', sets{i}, ME.message);
        end
    end
    fprintf('\nall settings finished in %.1f min\n', toc(t0)/60);

    %% summary
    summary = fullfile(outRoot,'summary.csv');
    fid = fopen(summary,'w');
    fprintf(fid,'setting,mode,seconds,mpsnr\n');
    fprintf('\n%-12s %-8s %10s %8s\n','setting','mode','seconds','MPSNR');
    for i = 1:numel(sets)
        f = fullfile(outRoot, sets{i}, 'metrics.csv');
        if exist(f,'file') ~= 2, continue; end
        C = readmatrix(f);              % column 1 is the text label -> NaN
        row = C(end,:);
        if isnan(row(3)), continue; end
        fprintf(fid,'%s,%s,%.2f,%.2f\n', sets{i}, mode, row(2), row(3));
        fprintf('%-12s %-8s %10.2f %8.2f\n', sets{i}, mode, row(2), row(3));
    end
    fclose(fid);
    fprintf('summary written to %s\n', summary);
end
