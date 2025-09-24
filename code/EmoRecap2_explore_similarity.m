%EmoRecap2
%Explore similarity data
%
%Author: Eric Fields
%Version Date: 24 September 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'sim_results'));


%% PLOT

close all;

s = 1:length(sub_ids);

%Heatmap properties
color_limits = [-0.3, 0.3];
color_map = turbo;

figure;
h1 = heatmap(round(EEG.times), round(EEG.times), mean(M_id(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h1.Title = 'Pearson r similarity for matched items';
h1.XDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h1.YDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h1.XLabel = 'Retrieval';
h1.YLabel = 'Encoding';

figure;
h2 = heatmap(round(EEG.times), round(EEG.times), mean(M_val_match(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h2.Title = 'Pearson r similarity for valence match';
h2.XDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h2.YDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h2.XLabel = 'Retrieval';
h2.YLabel = 'Encoding';

figure;
h3 = heatmap(round(EEG.times), round(EEG.times), mean(M_val_diff(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h3.Title = 'Pearson r similarity for valence mismatch';
h3.XDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h3.YDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h3.XLabel = 'Retrieval';
h3.YLabel = 'Encoding';

figure;
h4 = heatmap(round(EEG.times), round(EEG.times), mean(M_id(:, :, s) - M_val_match(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits * 0.2);
h4.Title = 'Pearson r similarity for matched - same valence';
h4.XDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h4.YDisplayLabels(~mod(EEG.times, 10) == 0) = {''};
h4.XLabel = 'Retrieval';
h4.YLabel = 'Encoding';


%% EXPLORE FREQUENCY PROPERTIES OF SIMILARITY

%TO DO


%% EXPLORE ONSET DELAY

%TO DO
