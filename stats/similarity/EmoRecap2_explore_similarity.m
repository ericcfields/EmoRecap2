%EmoRecap2
%Explore similarity data
%
%Author: Eric Fields
%Version Date: 7 November 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity', 'similarity_results_LD2FI.mat'));


%% PLOT BY MATCH

close all;

% sub_nums = 16;
sub_nums = 1:length(sGND.indiv_subnames);

%Heatmap properties
color_limits = [-0.1, 0.1];

figure;
h1 = EmoRecap2_plot_heatmap(sGND, 1:3, color_limits, sub_nums, 'Pearson r similarity for matched items');

figure;
h2 = EmoRecap2_plot_heatmap(sGND, 4:6, color_limits, sub_nums, 'Pearson r similarity for valence match');

figure;
h3 = EmoRecap2_plot_heatmap(sGND, 7, color_limits, sub_nums, 'Pearson r similarity for valence mismatch');

figure;
h4 = EmoRecap2_plot_heatmap(sGND, {1:3, 4:6}, color_limits*0.5, sub_nums, 'Pearson r similarity for matched - same valence');

return;


%% PLOT BY VALENCE

close all;

%Heatmap properties
color_limits = [-0.15, 0.15];
sub_nums = 1:length(sGND.indiv_subnames);

figure;
h1 = EmoRecap2_plot_heatmap(sGND, 1, color_limits, sub_nums, 'Pearson r similarity for POS matched items');
saveas(h1, fullfile(main_dir, 'stats', 'similarity_figures', 'POS_LD2FI.tif'));

figure;
h2 = EmoRecap2_plot_heatmap(sGND, 2, color_limits, sub_nums, 'Pearson r similarity for NEU matched items');
saveas(h2, fullfile(main_dir, 'stats', 'similarity_figures', 'NEU_LD2FI.tif'));

figure;
h3 = EmoRecap2_plot_heatmap(sGND, 3, color_limits, sub_nums, 'Pearson r similarity for NEG matched items');
saveas(h3, fullfile(main_dir, 'stats', 'similarity_figures', 'NEG_LD2FI.tif'));

figure;
h4 = EmoRecap2_plot_heatmap(sGND, {1, 2}, color_limits*0.5, sub_nums, 'Pearson r similarity for POS - NEU matched items');
saveas(h4, fullfile(main_dir, 'stats', 'similarity_figures', 'POS-NEU_LD2FI.tif'));

figure;
h5 = EmoRecap2_plot_heatmap(sGND, {3, 2}, color_limits*0.5, sub_nums, 'Pearson r similarity for NEG - NEU matched items');
saveas(h5, fullfile(main_dir, 'stats', 'similarity_figures', 'NEG-NEU_LD2FI.tif'));

figure;
h6 = EmoRecap2_plot_heatmap(sGND, {3, 1}, color_limits*0.5, sub_nums, 'Pearson r similarity for NEG - POS matched items');
saveas(h6, fullfile(main_dir, 'stats', 'similarity_figures', 'NEG-POS_LD2FI.tif'));



%% EXPLORE FREQUENCY PROPERTIES OF SIMILARITY

close all;
set(0, 'DefaulttextInterpreter', 'none'); %remove weird formatting with underscores

%parameters
sub_nums = 1;
sub_id = sGND.indiv_subnames{sub_nums};
time_pt = 220;

%Get difference between id match and valence match
sim_diff = squeeze(mean(sGND.avg_sim(:, :, 1:3, sub_nums), 3)) - squeeze(mean(sGND.avg_sim(:, :, 4:6, sub_nums), 3));

%find index for time point
[~, idx] = min(abs(sGND.time_pts - time_pt));

%Plot similarity
figure;
plot(sGND.time_pts, sim_diff(idx, :));
title(sprintf('%s: Similarity over time for encoding %d ms', sub_id, time_pt));

%Calculate spectral data
win_length = 256;
[pxx, f] = pwelch(sim_diff(idx, :), win_length, win_length/2, 1:30, 128);

%Plot spectral data and find frequency with largest power
[~, f_idx] = max(pxx(4:end));
fprintf('\n%s: Max frequency of similarity data = %d\n\n', sub_id, f(f_idx+3));
figure;
plot(f, pxx);
title(sprintf('%s: Spectral data of similarity for encoding %d ms', sub_id, time_pt));

%Get peak of alpha for this participant;
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>
EEG = pop_loadset('filename', [sGND.indiv_subnames{sub_nums} '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG,EEG, 0);
eeglab redraw;
pxx = NaN(30, size(EEG.data, 3));
for ep = 1:size(EEG.data, 3)
    for e = 1:30
        [pxx(e, ep, 1:30), f] = pwelch(EEG.data(e, :, ep), win_length, win_length/2, 1:30, EEG.srate);
    end
end
M_pxx = squeeze(mean(pxx, [1, 2]));
plot(f, M_pxx);
[~, f_idx] = max(M_pxx(4:end));
fprintf('\n%s: Max frequency of EEG = %d\n\n', sub_id, f(f_idx+3));
title(sprintf('%s: Spectral data for EEG', sub_id));



%% EXPLORE ONSET DELAY

%TO DO
