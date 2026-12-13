%Make images for a figure showing the similarity calculation method for
%EmoRecap2
%
%Author: Eric Fields
%Version Date: 12 December 2026

clearvars; close all;

main_dir = EmoRecap2_main_dir();

[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

%Import data
sub_id = '21_EmoRecap2';
EEG = pop_loadset('filename',[sub_id, '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);


%% CALCULATE SIMILARITY

%Parameters
lp_filt_cutoff = 30;
sampling_rate = 128;
chan_idx = 1:30;
n_chan = length(chan_idx);
similarity_time_window = [-200, 1800];

%Find encoding and retrieval epochs and matching relationships
warning('on');
[enc_FI_eps, ret_LD_eps, match_ids, unval_match_ids] = EmoRecap2_find_match_ids(EEG, true, true);
n_match_trials = sum(unval_match_ids==3, 'all');
fprintf('%d (%.1f%%) matching trials are usable.\n', n_match_trials , 100*n_match_trials / sum(abs(unval_match_ids)==3, 'all'));

%Choose an encoding-retrieval pair
enc_ep = 15;
ret_ep = 2;
assert(match_ids(enc_ep, ret_ep) == 33);

%Low pass filter EEG
EEG  = pop_basicfilter(EEG, 1:32, 'Cutoff', lp_filt_cutoff, 'Design', 'butter', 'Filter', 'lowpass', 'Order',  2, 'RemoveDC', 'off');
EEG.setname = [EEG.setname '_LPfilt'];
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

%Downsample EEG
EEG = pop_resample(EEG, sampling_rate);
EEG.setname = strrep(EEG.setname, ' resampled', '_dsmpl');
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

%Get indices for analysis time window
[~, start_time_idx] = min(abs(EEG.times - similarity_time_window(1)));
[~, end_time_idx]   = min(abs(EEG.times - similarity_time_window(2)));
time_pts = EEG.times(start_time_idx:end_time_idx);

%Calculate similarity
enc_data = EEG.data(chan_idx, start_time_idx:end_time_idx, enc_ep);
ret_data = EEG.data(chan_idx, start_time_idx:end_time_idx, ret_ep);
sim_vals = corr(enc_data, ret_data);

%% MAKE SIMILARITY HEATMAP

figure;
hm = heatmap(time_pts, time_pts, sim_vals, 'Colormap', turbo, 'ColorLimits', [-0.71, 0.71], 'MissingDataColor',[0.9, 0.9, 0.9]);
hm.FontSize = 14;
hm.XDisplayLabels(~mod(time_pts, 10) == 0) = {''};
hm.YDisplayLabels(~mod(time_pts, 10) == 0) = {''};
hm.XLabel = 'Retrieval';
hm.YLabel = 'Encoding';
hm.GridVisible = 'off';


%% GET TRIAL VOLTAGES AND SCALP MAPS

enc_sim_time_pt = 59;
assert(time_pts(enc_sim_time_pt) == 250);
enc_eeg_time_pt = 289;
assert(EEG.times(enc_eeg_time_pt) == 250);

ret_sim_time_pt = 91;
assert(time_pts(ret_sim_time_pt) == 500);
ret_eeg_time_pt = 321;
assert(EEG.times(ret_eeg_time_pt) == 500);

chan_labels = {EEG.chanlocs(chan_idx).labels}';
enc_voltage = EEG.data(chan_idx, enc_eeg_time_pt, enc_ep);
enc_voltage = table(chan_labels, enc_voltage);
fprintf('Encoding Voltage\n');
disp(enc_voltage);
writetable(enc_voltage, 'C:\Users\E_FIELDS2\Desktop\encoding_voltage.csv');

figure;
topoplot(enc_voltage{:, 2}, EEG.chanlocs, 'maplimits', [-25, 25], 'colormap', turbo);
title('ENCODING');

ret_voltage = EEG.data(chan_idx, ret_eeg_time_pt, ret_ep);
ret_voltage = table(chan_labels, ret_voltage);
fprintf('Retrieval Voltage\n');
disp(ret_voltage);
writetable(ret_voltage, 'C:\Users\E_FIELDS2\Desktop\retrieval_voltage.csv');

figure;
topoplot(ret_voltage{:, 2}, EEG.chanlocs, 'maplimits', [-25, 25], 'colormap', turbo);
title('RETRIEVAL');

t_corr = corr(enc_voltage{:, 2}, ret_voltage{:, 2});

eeglab redraw;