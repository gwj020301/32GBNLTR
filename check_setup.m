function check_setup()
%CHECK_SETUP  Verify that the runner can start on this machine.
%
%   Reports MATLAB version, free RAM, toolbox presence, the third-party
%   NLTR code and the data files. Nothing is modified.

    root = fileparts(mfilename('fullpath'));
    fprintf('\n--- NLTR baseline: environment check ---\n');

    try
        rel = matlabRelease.Release;
    catch
        v = ver('MATLAB'); rel = v.Release;   %#ok<VERMATLAB>
    end
    fprintf('MATLAB            : %s  (%s)\n', rel, version);

    if license('test','Distrib_Computing_Toolbox') == 1
        fprintf('Parallel Toolbox  : available\n');
    else
        fprintf('Parallel Toolbox  : MISSING - parfor will fall back to serial\n');
    end

    try
        m = memory;
        fprintf('RAM free now      : %.1f GB\n', m.MemAvailableAllArrays/2^30);
    catch
        fprintf('RAM free now      : unavailable on this platform\n');
    end
    fprintf('RAM needed        : ~13 GB for 200x200x210 at the paper settings\n');

    nltr = fullfile(root,'third_party','NLTR','TRD_function','NLTR_DeNoising.m');
    if exist(nltr,'file') == 2
        fprintf('NLTR source       : OK\n');
    else
        fprintf('NLTR source       : MISSING - see third_party/README.md\n');
    end

    need = { fullfile(root,'data','simu_WDC','simu_WDC.mat')
             fullfile(root,'data','simu_WDC','wdc_gd','wdc_gd.mat')
             fullfile(root,'data','simu_honghu','simu_Honghu.mat')
             fullfile(root,'data','simu_honghu','honghu_gd','honghu_gd.mat') };
    fprintf('data files        :\n');
    for i = 1:numel(need)
        if exist(need{i},'file') == 2
            fprintf('  [OK]      %s\n', strrep(need{i}, [root filesep], ''));
        else
            fprintf('  [MISSING] %s\n', strrep(need{i}, [root filesep], ''));
        end
    end

    fprintf('--- done ---\n\n');
end
