%EmoRecap2
%Statistical analysis of similarity data
%
%Author: Eric Fields
%Version Date: 17 October 2025

eeglab;

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity_results_LDdiff2FI.mat'));


%% ANALYSIS PARAMETERS

%Cluster test parameters
n_perm = 1e3;
alpha = 0.05;
thresh_p = 0.01;

%Create "channel neighbor" matrix
chan_hood = zeros(length(sGND.time_pts));
for i = 1:length(sGND.time_pts)
    for j = 1:length(sGND.time_pts)
        if abs(i - j) <= 1
            chan_hood(i,j) = 1;
        end
    end
end


%% CLUSTER TEST

%Get data
data(:, :, 1, :) = sGND.M_id;
data(:, :, 2, :) = sGND.M_val_match;
data(:, :, 3, :) = sGND.M_val_diff;

%Calculate cluster test
test_results = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);
test_results(2) = calc_Fclust(data(:, :, 1:2, :), [], 3, n_perm, alpha, chan_hood, thresh_p);


%% PLOT

%Get id match vs. val match masked for significance
hm_data = mean(sGND.M_id - sGND.M_val_match, 3);
hm_data(~test_results(2).h) = NaN;

%Plot parameters
color_map = turbo;
color_limits = [-0.04, 0.04];

figure;
h4 = heatmap(round(sGND.time_pts), round(sGND.time_pts), hm_data, 'Colormap', color_map, 'ColorLimits', color_limits);
h4.Title = 'Pearson r similarity for matched item - matched valence';
h4.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.XLabel = 'Retrieval';
h4.YLabel = 'Encoding';
