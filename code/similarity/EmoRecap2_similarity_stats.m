%EmoRecap2
%Statistical analysis of similarity data
%
%Author: Eric Fields
%Version Date: 4 November 2025

eeglab;

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity_results_LD2FI.mat'));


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


%% MATCH ID VS. VALENCE MATCH

%Get data
data(:, :, 1, :) = mean(sGND.avg_sim(:, :, 1:3, :), 3);
data(:, :, 2, :) = mean(sGND.avg_sim(:, :, 4:6, :), 3);
data(:, :, 3, :) = sGND.avg_sim(:, :, 7, :);

%Calculate cluster test
test_results = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);
test_results(2) = calc_Fclust(data(:, :, 1:2, :), [], 3, n_perm, alpha, chan_hood, thresh_p);

%%% PLOT %%%

color_limits = [-0.02, 0.02];
figure;
h1 = EmoRecap2_plot_heatmap(sGND, {1:3, 4:6}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for matched - same valence', test_results(2).h);


%% EFFECT OF VALENCE FOR MATCHED ITEMS

color_limits = [-0.02, 0.02];

test_results = calc_Fclust(sGND.avg_sim(:, :, 1:2, :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h1 = EmoRecap2_plot_heatmap(sGND, {1, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for matched POS - NEU', test_results(1).h);

test_results(2) = calc_Fclust(sGND.avg_sim(:, :, [2, 3], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h2 = EmoRecap2_plot_heatmap(sGND, {3, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for matched NEG - NEU', test_results(2).h);

test_results(3) = calc_Fclust(sGND.avg_sim(:, :, [1, 3], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h3 = EmoRecap2_plot_heatmap(sGND, {3, 1}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for matched NEG - POS', test_results(3).h);


%% VALENCE X MATCH TYPE (ID VS. VALENCE)

%Get data formatted for testing interaction
n_time_pts = length(sGND.time_pts);
n_subs = length(sGND.indiv_subnames);
int_data = reshape(sGND.avg_sim(:, :, 1:6, :), [n_time_pts, n_time_pts, [3, 2], n_subs]);

%Test valence x match type interaction
test_results = calc_Fclust(int_data, [], [3, 4], n_perm, alpha, chan_hood, thresh_p);
