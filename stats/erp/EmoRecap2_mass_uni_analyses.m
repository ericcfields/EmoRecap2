%Mass univariate statistical anlysis for EmoRecap2
%
%Author: Eric Fields
%Version Date: 26 March 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% SET-UP

%Make sure all EEGLAB functions are on the MATLAB path
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;
clearvars; close all;

%Paths
main_dir = EmoRecap2_main_dir();
mua_dir = fullfile(main_dir, 'stats', 'erp');
cd(mua_dir);

%Load GND
load(fullfile(mua_dir, 'EmoRecap2_128Hz.GND'), '-mat');


%% VALENCE ANALYSIS

%Define some variables
time_windows = {[200, 1000], [0, 1100]};
chans        = {{'CP3', 'CPZ', 'CP4', 'P3', 'PZ', 'P4'}, {GND.chanlocs.labels}};

for i = 1:length(time_windows)
    
    time_wind = time_windows{i};

    GND = EmoRecap2_cluster_oneway(GND, [3, 1, 2], 'Valence', time_wind, chans{i}, 'EmoRecap2_encLD');
    close all;

    GND = EmoRecap2_cluster_oneway(GND, [6, 4, 5], 'Valence', time_wind, chans{i}, 'EmoRecap2_encFI');
    close all;

    GND = EmoRecap2_cluster_oneway(GND, [9, 7, 8], 'Valence', time_wind, chans{i}, 'EmoRecap2_retLD_old');
    close all;

    GND = EmoRecap2_cluster_oneway(GND, [12, 10, 11], 'Valence', time_wind, chans{i}, 'EmoRecap2_retLD_new');
    close all;

end


%% OLD/NEW ANALYSIS

%Define some variables
time_windows = {[200, 500], [500 1000], [0, 1100]};
chans        = {{'FP1', 'FP2', 'F3', 'FZ', 'F4', 'FC3', 'FCZ', 'FC4'}, {'CP3', 'CPZ', 'CP4', 'P3', 'PZ', 'P4'}, {GND.chanlocs.labels}};


for i = 1:length(time_windows)

    time_wind = time_windows{i};

    GND = EmoRecap2_cluster_oneway(GND, 15:16, 'OldNew', time_wind, chans{i}, 'EmoRecap2_retLD');
    close all;
    
    GND = FclustGND(GND, ...
                    'bins', 7:12, ...  
                    'factor_names', {'Valence', 'OldNew'}, ...  
                    'factor_levels', [3, 2], ...
                    'time_wind', time_wind, ...
                    'include_chans', chans{i}, ...
                    'chan_hood', 0.085, ...
                    'n_perm', 1e5, ...
                    'thresh_p', 0.01, ...
                    'plot_raster', 'no', ...
                    'save_GND', 'no', ...
                    'output_file', fullfile('results', sprintf('EmoRecap2_ValenceXOldNew_%d-%d.xlsx', time_wind(1), time_wind(2))), ...
                    'verblevel', 2);
    %Show and save raster plots for significant effects
    save_sig_rasters(GND, length(GND.F_tests), 'results', sprintf('EmoRecap2_ValenceXOldNew_%d-%d', time_wind(1), time_wind(2)));
    close all;

end


%% SAVE GND

%Save GND with results
GND = save_matmk(GND, 'EmoRecap2_128Hz_wResults.GND', GND.filepath, 1);
