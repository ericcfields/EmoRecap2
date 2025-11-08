%Mass univariate statistical anlysis for EmoRecap2
%
%Author: Eric Fields
%Version Date: 8 November 2025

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
time_windows = {[300, 1000], [0, 1100]};
chans        = {{'CP3', 'CPZ', 'CP4', 'P3', 'PZ', 'P4'}, {GND.chanlocs.labels}};

for i = 1:length(time_windows)
    
    time_wind = time_windows{i};

    GND = EmoRecap2_cluster_oneway(GND, [3, 1, 2], 'Valence', time_wind, chans{i}, 'EmoRecap2_encLD');
    close all;

    GND = EmoRecap2_cluster_oneway(GND, [6, 4, 5], 'Valence', time_wind, chans{i}, 'EmoRecap2_encFI');
    close all;

    GND = EmoRecap2_cluster_oneway(GND, [9, 7, 8], 'Valence', time_wind, chans{i}, 'EmoRecap2_retLD');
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

end


%% OLD/NEW X VALENCE ANALYSIS

%TO DO


%% SAVE GND

%Save GND with results
GND = save_matmk(GND, 'EmoRecap2_128Hz_wResults.GND', GND.filepath, 1);
