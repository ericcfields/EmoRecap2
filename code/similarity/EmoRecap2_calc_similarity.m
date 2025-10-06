%EmoRecap2: Calculate encoding-retrieval similarity
%
%Author: Eric Fields
%Version Date: 4 October 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% SET-UP

clearvars; close all;

main_dir = EmoRecap2_main_dir();

% sub_ids = {'21_EmoRecap2'};
data_log = readtable(fullfile(main_dir, 'EmoRecap2_EEG_DataLog.xlsx'));
sub_ids = data_log{ismember(data_log.Usable, {'YES', 'PROBABLY'}), 'Sub_ID'};

%Analysis parameters
lp_filt_cutoff = 30;
sampling_rate = 128;
n_time_pts = 269;

%Save results as
output_file = fullfile(main_dir, 'stats', 'similarity_results_LD2FI_alpha.mat');


%% CALCULATE SIMIALRITY FOR ALL SUBJECTS

%Pre-allocate
sGND = struct;
sGND.indiv_subnames = sub_ids;
sGND.time_pts = NaN(1, n_time_pts);
sGND.M_id = NaN(n_time_pts, n_time_pts, length(sub_ids));
sGND.M_val_match = NaN(n_time_pts, n_time_pts, length(sub_ids));
sGND.M_val_diff = NaN(n_time_pts, n_time_pts, length(sub_ids));

tic;
for s = 1:length(sub_ids)

    %%%%% LOAD & PREP DATA %%%%%

    sub_id = sub_ids{s};

    %start/re-start EEGLAB
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>
    
    %Load data
    EEG = pop_loadset('filename', [sub_id '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG);
    
    %Low pass filter
    EEG  = pop_basicfilter(EEG, 1:32, 'Cutoff', lp_filt_cutoff, 'Design', 'butter', 'Filter', 'lowpass', 'Order',  2, 'RemoveDC', 'off' );
    EEG.setname = [EEG.setname '_LPfilt'];
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
    %Downsample
    EEG = pop_resample(EEG, sampling_rate);
    EEG.setname = strrep(EEG.setname, ' resampled', '_dsmpl');
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    assert(size(EEG.data, 2) == n_time_pts);

    %Get alpha power
    EEG = get_tf_eeg(EEG, 8:12, 5, [min(EEG.times), max(EEG.times)], false);
    tf_bsln = mean(EEG.tf.power(:, (EEG.times<0), :, :), 2);
    EEG.tf.db = 10 * log10(EEG.tf.power ./ tf_bsln);
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);


    %%%%% CALCULATE SIMILARITIES %%%%%

    %Find encoding and retrieval epochs and matching relationships
    [enc_FI_ep, ret_LD_ep, match_ids] = EmoRecap2_find_match_ids(EEG);

    %Check trial numbers
    n_enc_trials = length(enc_FI_ep);
    n_ret_trials = length(ret_LD_ep);
    if n_enc_trials ~= 192
        fprintf('%d encoding trials for %s\n', n_enc_trials, sub_id);
    end
    if n_ret_trials ~= 192
        fprintf('%d retrieval trials for %s\n', n_ret_trials, sub_id);
    end
    
    %Calculate similarity for all pairwise combinations of time points
    sim_vals = NaN(n_enc_trials, n_ret_trials, n_time_pts, n_time_pts, 'single');
    for i = 1:length(enc_FI_ep)
        for j = 1:length(ret_LD_ep)

            %Get epoch numbers
            enc_ep = enc_FI_ep(i);
            ret_ep = ret_LD_ep(j);

            %ret LD to enc FI similarity
            % enc_data = EEG.data(1:30, :, enc_ep);
            % ret_data = EEG.data(1:30, :, ret_ep);

            %(ret LD - enc LD) to FI similarity
            % enc_data = EEG.data(1:30, :, enc_ep);
            % assert(EEG.epoch(enc_ep-1).eventbini(1) == EEG.epoch(enc_ep).eventbini(1) - 3)
            % ret_data = EEG.data(1:30, :, ret_ep) - EEG.data(1:30, :, enc_ep-1);

            %alpha power: ret LD to enc FI similarity
            enc_data = mean(EEG.tf.db(1:30, :, enc_ep, :), 4);
            ret_data = mean(EEG.tf.db(1:30, :, ret_ep, :), 4);

            %Calculate simiarlity
            sim_vals(i, j, :, :) = corr(enc_data, ret_data);

        end
    end
    
    %%%%% UPDATE STRUCT %%%%%

    if s == 1
        sGND.time_pts = EEG.times;
    else
        assert(isequal(sGND.time_pts, EEG.times));
    end
    
    %Average over subsets of trials for each time point
    for t1 = 1:n_time_pts
        for t2 = 1:n_time_pts
            sim_subset = squeeze(sim_vals(:, :, t1, t2));
            sGND.M_id(t1, t2, s) = mean(sim_subset(match_ids==3));
            sGND.M_val_match(t1, t2, s) = mean(sim_subset(match_ids==2));
            sGND.M_val_diff(t1, t2, s) = mean(sim_subset(match_ids==1));
        end
    end

end
toc;

eeglab redraw;


%% SAVE RESULTS

if output_file
    save(output_file, 'sGND');
end
