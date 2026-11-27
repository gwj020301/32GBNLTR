function run_nltr_baseline(dataset, mode, dataRoot, outRoot)
%RUN_NLTR_BASELINE  Run the NLTR denoiser with the settings used in our paper.
%
%   run_nltr_baseline                       % HongHu_C1, paper settings
%   run_nltr_baseline('WDC_C1')             % choose the setting
%   run_nltr_baseline('HongHu_C1','fast')   % 2x100 instead of 4x200
%   run_nltr_baseline('WDC_C1','paper','data','results')
%
%   The function writes <outRoot>/<dataset>/NLTR.mat (field X) and appends one
%   row to <outRoot>/<dataset>/metrics.csv.
%
%   Requirements: MATLAB R2021b+, Parallel Computing Toolbox, >= 32 GB RAM for
%   200x200x210 at the paper settings. See README.md.

    if nargin < 1 || isempty(dataset), dataset = 'HongHu_C1'; end
    if nargin < 2 || isempty(mode),    mode    = 'paper';     end

    root = fileparts(mfilename('fullpath'));
    if nargin < 3 || isempty(dataRoot), dataRoot = fullfile(root,'data');    end
    if nargin < 4 || isempty(outRoot),  outRoot  = fullfile(root,'results'); end

    %% ---- third-party code -------------------------------------------------
    nltrDir = fullfile(root,'third_party','NLTR');
    assert(exist(fullfile(nltrDir,'TRD_function','NLTR_DeNoising.m'),'file') == 2, ...
        'NLTR source not found in third_party/NLTR. See third_party/README.md.');
    addpath(genpath(fullfile(nltrDir,'TRD_function')));
    addpath(genpath(fullfile(nltrDir,'quality_assess')));

    %% ---- dataset table ----------------------------------------------------
    %  name        noisy file (relative to dataRoot)              noisy var  clean file                    clean var  sigma(0-255)
    D = { 'WDC_C1',   fullfile('simu_WDC','wdc_gd','wdc_gd.mat'),         'Nhsi',  fullfile('simu_WDC','simu_WDC.mat'),          'Ohsi',  40
          'WDC_C4',   fullfile('simu_WDC','wdc_gsdi','wdc_gsdi.mat'),     'Nhsi',  fullfile('simu_WDC','simu_WDC.mat'),          'Ohsi',  40
          'HongHu_C1',fullfile('simu_honghu','honghu_gd','honghu_gd.mat'),'Nhsi',  fullfile('simu_honghu','simu_Honghu.mat'),    'Ohsi',  40
          'HongHu_C4',fullfile('simu_honghu','honghu_gsdi','honghu_gsdi.mat'),'Nhsi',fullfile('simu_honghu','simu_Honghu.mat'),  'Ohsi',  40 };

    row = find(strcmp(D(:,1), dataset), 1);
    assert(~isempty(row), 'Unknown dataset "%s". Add it to the table in run_nltr_baseline.m.', dataset);
    noisyFile = fullfile(dataRoot, D{row,2});
    cleanFile = fullfile(dataRoot, D{row,4});
    assert(exist(noisyFile,'file') == 2, 'Missing input file: %s', noisyFile);

    %% ---- load and normalise ----------------------------------------------
    S = load(noisyFile);  Y = minmax01(double(S.(D{row,3})));  clear S;
    [m, n, b] = size(Y);
    if exist(cleanFile,'file') == 2
        T = load(cleanFile);  O = minmax01(double(T.(D{row,5})));  clear T;
    else
        O = [];
    end

    %% ---- parameters -------------------------------------------------------
    [par, TP] = ParSetTR(D{row,6});
    switch lower(mode)
        case 'paper'   % published preset, unchanged
        case 'fast'
            par.deNoisingIter = 2;
            TP.maxiter        = 100;
        otherwise
            error('mode must be ''paper'' or ''fast'' (got "%s")', mode);
    end

    fprintf('\n=== NLTR | %s | mode=%s ===\n', dataset, mode);
    fprintf('size       : %d x %d x %d\n', m, n, b);
    fprintf('sigma(0-255): %d\n', D{row,6});
    fprintf('outer=%d  inner_TR=%d  K=%d  step=%d  rank=%s\n', ...
        par.deNoisingIter, TP.maxiter, par.patnum, par.step, mat2str(TP.r));

    %% ---- parallel pool ----------------------------------------------------
    try
        pool = gcp('nocreate');
        if isempty(pool), pool = parpool('Processes'); end
        fprintf('parallel pool : %d workers\n', pool.NumWorkers);
    catch ME
        warning('run_nltr_baseline:noPool', ...
            'Parallel pool unavailable (%s); NLTR will run serially.', ME.message);
    end

    %% ---- run --------------------------------------------------------------
    t = tic;
    X = NLTR_DeNoising(Y, par, TP);
    elapsed = toc(t);

    nNan = sum(isnan(X(:)));
    if nNan > 0
        warning(['%d NaN pixels (%.3f%%). The result is not usable; keep K = 200 ' ...
                 'and do not subsample the key patches.'], nNan, 100*nNan/numel(X));
    end

    v = NaN;
    if ~isempty(O), v = mpsnr(O, X); end
    fprintf('done in %.1f s | MPSNR = %.2f dB | NaN = %d\n', elapsed, v, nNan);

    %% ---- save -------------------------------------------------------------
    outDir = fullfile(outRoot, dataset);
    if exist(outDir,'dir') ~= 7, mkdir(outDir); end
    save(fullfile(outDir,'NLTR.mat'),'X','-v7.3');
    fid = fopen(fullfile(outDir,'metrics.csv'),'a');
    if fid < 0, error('Cannot write %s', outDir); end
    fprintf(fid,'NLTR,%.2f,%.2f\n', elapsed, v);
    fclose(fid);
    fprintf('saved : %s\n', fullfile(outDir,'NLTR.mat'));
end

% -------------------------------------------------------------------------
function Y = minmax01(X)
    [m,n,b] = size(X); Y = zeros(m,n,b);
    for k = 1:b
        t = X(:,:,k); lo = min(t(:)); hi = max(t(:));
        if hi > lo, Y(:,:,k) = (t - lo)/(hi - lo); else, Y(:,:,k) = t; end
    end
end

function v = mpsnr(O, D)
    D = minmax01(D); [~,~,b] = size(O); s = 0;
    for k = 1:b
        mse = mean((O(:,:,k) - D(:,:,k)).^2,'all');
        s = s + 10*log10(1/max(mse,eps));
    end
    v = s/b;
end
