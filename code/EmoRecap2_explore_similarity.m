%EmoRecap2
%Explore similarity data
%
%Author: Eric Fields
%Version Date: 3 October 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity_results'));


%% PLOT

close all;

s = 1:length(sGND.indiv_subnames);

%Heatmap properties
color_limits = [-0.3, 0.3];
color_map = turbo;

figure;
h1 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.M_id(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h1.Title = 'Pearson r similarity for matched items';
h1.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h1.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h1.XLabel = 'Retrieval';
h1.YLabel = 'Encoding';

figure;
h2 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.M_val_match(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h2.Title = 'Pearson r similarity for valence match';
h2.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h2.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h2.XLabel = 'Retrieval';
h2.YLabel = 'Encoding';

figure;
h3 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.M_val_diff(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits);
h3.Title = 'Pearson r similarity for valence mismatch';
h3.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h3.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h3.XLabel = 'Retrieval';
h3.YLabel = 'Encoding';

figure;
h4 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.M_id(:, :, s) - sGND.M_val_match(:, :, s), 3), 'Colormap', color_map, 'ColorLimits', color_limits * 0.2);
h4.Title = 'Pearson r similarity for matched - same valence';
h4.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.XLabel = 'Retrieval';
h4.YLabel = 'Encoding';


%% EXPLORE FREQUENCY PROPERTIES OF SIMILARITY

%TO DO


%% EXPLORE ONSET DELAY

%TO DO
