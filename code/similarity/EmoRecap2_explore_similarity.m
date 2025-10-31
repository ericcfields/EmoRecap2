%EmoRecap2
%Explore similarity data
%
%Author: Eric Fields
%Version Date: 4 October 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity_results_LD2FI.mat'));


%% PLOT

close all;

% s = 16;
s = 1:length(sGND.indiv_subnames);

%Heatmap properties
color_limits = [-0.1, 0.1];
color_map = turbo;

figure;
h1 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.avg_sim(:, :, 1:3, s), [3, 4]), 'Colormap', color_map, 'ColorLimits', color_limits);
h1.Title = 'Pearson r similarity for matched items';
h1.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h1.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h1.XLabel = 'Retrieval';
h1.YLabel = 'Encoding';

figure;
h2 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.avg_sim(:, :, 4:6, s), [3, 4]), 'Colormap', color_map, 'ColorLimits', color_limits);
h2.Title = 'Pearson r similarity for valence match';
h2.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h2.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h2.XLabel = 'Retrieval';
h2.YLabel = 'Encoding';

figure;
h3 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.avg_sim(:, :, 7, s), [3, 4]), 'Colormap', color_map, 'ColorLimits', color_limits);
h3.Title = 'Pearson r similarity for valence mismatch';
h3.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h3.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h3.XLabel = 'Retrieval';
h3.YLabel = 'Encoding';

figure;
h4 = heatmap(round(sGND.time_pts), round(sGND.time_pts), mean(sGND.avg_sim(:, :, 1:3, s) - sGND.avg_sim(:, :, 4:6, s), [3, 4]), 'Colormap', color_map, 'ColorLimits', color_limits * 0.5);
h4.Title = 'Pearson r similarity for matched - same valence';
h4.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h4.XLabel = 'Retrieval';
h4.YLabel = 'Encoding';

return;


%% EXPLORE FREQUENCY PROPERTIES OF SIMILARITY

close all;
set(0, 'DefaulttextInterpreter', 'none'); %remove weird formatting with underscores

%parameters
s = 1;
sub_id = sGND.indiv_subnames{s};
time_pt = 220;

%Get difference between id match and valence match
sim_diff = squeeze(mean(sGND.avg_sim(:, :, 1:3, s), 3)) - squeeze(mean(sGND.avg_sim(:, :, 4:6, s), 3));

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
EEG = pop_loadset('filename', [sGND.indiv_subnames{s} '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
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
