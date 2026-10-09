%EmoRecap2: Calculate encoding-retrieval similarity
%
%Author: Eric Fields
%Version Date: 9 October 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% SET-UP

clearvars; close all;

main_dir = EmoRecap2_main_dir();

% similarity_types = {'LD2FI', 'LDdiff2FI', 'LD2FI_alpha', 'LD2FI_spec', 'LD2FI_freq'};
similarity_types = {'LD2FI_alpha', 'LD2FI_spec', 'LDdiff2FI', 'LD2FI_freq'};
% similarity_types = {'LD2FI'};

% sub_ids = {'01_EmoRecap2'};
data_log = readtable(fullfile(main_dir, 'EmoRecap2_EEG_DataLog.xlsx'));
sub_ids = data_log{ismember(data_log.Usable, {'YES', 'PROBABLY', 'MAYBE'}), 'Sub_ID'};

%Parameters
lp_filt_cutoff = 30;
sampling_rate = 128;
chan_idx = 1:30;
n_chan = length(chan_idx);

save_results = true;


%% CALCULATE SIMIALRITY FOR ALL SUBJECTS

for m = 1:length(similarity_types)

    similarity_type = similarity_types{m};

    %Time window for analysis
    if any(strcmp({'LD2FI_alpha', 'LD2FI_spec', 'LD2FI_freq'}, similarity_type))
        similarity_time_window = [-500, 1800];
        n_time_pts = 295;
    else
        similarity_time_window = [-200, 1800];
        n_time_pts = 257;
    end

    %Pre-allocate
    sGND = struct;
    sGND.similarity_type = similarity_type;
    sGND.indiv_subnames = sub_ids;
    sGND.time_pts = NaN(1, n_time_pts);
    sGND.chanlocs = [];
    sGND.frequencies = [];
    if strcmp(similarity_type, 'LD2FI_freq')
        sGND.avg_sim = NaN(n_chan, n_time_pts, n_time_pts, 7, length(sub_ids));
    else
        sGND.avg_sim = NaN(n_time_pts, n_time_pts, 7, length(sub_ids));
    end
    sGND.bin_counts = NaN(length(sub_ids), 7);
    sGND.intercepts = NaN(n_time_pts, n_time_pts, 12, length(sub_ids));
    sGND.slopes = NaN(n_time_pts, n_time_pts, 12, length(sub_ids));
    
    tic;
    for s = 1:length(sub_ids)
    
        %%%%% LOAD & PREP DATA %%%%%
    
        sub_id = sub_ids{s};

        %start/re-start EEGLAB
        [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>
        
        %Load data
        EEG = pop_loadset('filename', [sub_id '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG);

        %Strip impedance data so that chanlocs match
        EEG.chanlocs = rmfield(EEG.chanlocs, 'impedance');
        EEG.chanlocs = rmfield(EEG.chanlocs, 'median_impedance');
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
        %Get ERSP
        if strcmp(similarity_type, 'LD2FI_alpha')
            sGND.frequencies = 8:12;
            EEG = get_tf_eeg(EEG, sGND.frequencies, 5, [], false, [-500, -200]);
            [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        elseif strcmp(similarity_type, 'LD2FI_spec')
            sGND.frequencies = [4:12 14:2:30 34:4:70];
            EEG = get_tf_eeg(EEG, sGND.frequencies, 7, [], false, [-500, -200]);
            [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        elseif strcmp(similarity_type, 'LD2FI_freq')
            sGND.frequencies = [4:12 14:2:30 34:4:70];
            EEG = get_tf_eeg(EEG, sGND.frequencies, 7, [], false, [-500, -200]);
            [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        end
        
        %Low pass filter EEG
        EEG  = pop_basicfilter(EEG, 1:32, 'Cutoff', lp_filt_cutoff, 'Design', 'butter', 'Filter', 'lowpass', 'Order',  2, 'RemoveDC', 'off');
        EEG.setname = [EEG.setname '_LPfilt'];
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        
        %Downsample EEG
        EEG = pop_resample(EEG, sampling_rate);
        EEG.setname = strrep(EEG.setname, ' resampled', '_dsmpl');
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
        %Downsample tf
        if ismember(similarity_type, {'LD2FI_spec', 'LD2FI_alpha', 'LD2FI_freq'})
            dsmpl_idx = ismember(EEG.tf.time_pts, EEG.times);
            EEG.tf.time_pts = EEG.tf.time_pts(dsmpl_idx);
            EEG.tf.power = EEG.tf.power(:, dsmpl_idx, :, :);
            EEG.tf.db = EEG.tf.db(:, dsmpl_idx, :, :);
            [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        end
    
        %Get indices for analysis time window
        [~, start_time_idx] = min(abs(EEG.times - similarity_time_window(1)));
        [~, end_time_idx]   = min(abs(EEG.times - similarity_time_window(2)));
        assert(n_time_pts == end_time_idx - start_time_idx + 1);

    
        %%%%% CALCULATE SIMILARITIES %%%%%
    
        %Find encoding and retrieval epochs and matching relationships
        warning('on');
        [enc_FI_eps, ret_LD_eps, match_ids, unval_match_ids] = EmoRecap2_find_match_ids(EEG, true, true);
        n_match_trials = sum(unval_match_ids==3, 'all');
        fprintf('%d (%.1f%%) matching trials are usable.\n', n_match_trials , 100*n_match_trials / sum(ismember(abs(unval_match_ids), [3, 103]), 'all'));
    
        %Check trial numbers
        n_enc_trials = length(enc_FI_eps);
        n_ret_trials = length(ret_LD_eps);
        if n_enc_trials ~= 192
            fprintf('%d encoding trials for %s\n', n_enc_trials, sub_id);
        end
        if n_ret_trials ~= 192
            fprintf('%d retrieval trials for %s\n', n_ret_trials, sub_id);
        end
        
        %Calculate similarity for all pairwise combinations of time points
        if strcmp(similarity_type, 'LD2FI_freq')
            n1 = 0; n2 = 0; n3 = 0; n4 = 0; n5 = 0; n6 = 0; n7 = 0;
            sim = NaN(n_chan, n_time_pts, n_time_pts);
            M1 = zeros(n_chan, n_time_pts, n_time_pts); M2 = zeros(n_chan, n_time_pts, n_time_pts); M3 = zeros(n_chan, n_time_pts, n_time_pts); 
            M4 = zeros(n_chan, n_time_pts, n_time_pts); M5 = zeros(n_chan, n_time_pts, n_time_pts); M6 = zeros(n_chan, n_time_pts, n_time_pts); 
            M7 = zeros(n_chan, n_time_pts, n_time_pts);
        else
            sim_vals = NaN(n_enc_trials, n_ret_trials, n_time_pts, n_time_pts, 'single');
        end
        for i = 1:length(enc_FI_eps)
            for j = 1:length(ret_LD_eps)
    
                %Get epoch numbers
                enc_ep = enc_FI_eps(i);
                ret_ep = ret_LD_eps(j);
    
                %Find encoding and retrieval data based on similarity type
                if strcmp(similarity_type, 'LD2FI')
                    enc_data = EEG.data(chan_idx, start_time_idx:end_time_idx, enc_ep);
                    ret_data = EEG.data(chan_idx, start_time_idx:end_time_idx, ret_ep);
                elseif strcmp(similarity_type, 'LDdiff2FI')
                    enc_data = EEG.data(chan_idx, start_time_idx:end_time_idx, enc_ep);
                    %Find epoch for encoding line drawing matching the current retrieval line drawing
                    idx = find(abs(unval_match_ids(:, j)) == 3 | abs(unval_match_ids(:, j)) == 103); %Find the encoding trial that matches the current retrieval trial
                    if isempty(idx)
                        ret_data = NaN(n_chan, n_time_pts, 1);
                    else
                        %get the epoch for the matching encoding LD
                        assert(isscalar(idx));
                        enc_LD_ep = enc_FI_eps(idx) - 1;
                        %Make sure they actually match
                        assert(get_epoch_first_bin(EEG, ret_ep) - get_epoch_first_bin(EEG, enc_LD_ep) == 6);
                        [ret_item_ec, ret_ep_ec] = EmoRecap2_get_item_ec(EEG, ret_ep);
                        [enc_item_ec, enc_ep_ec] = EmoRecap2_get_item_ec(EEG, enc_LD_ep);
                        assert(ret_ep_ec - enc_ep_ec == 30);
                        assert(ret_item_ec == enc_item_ec);
                        %Calculate retrieval data as the difference betwen the retrieval line drawing and encoding line drawing
                        ret_data = EEG.data(chan_idx, start_time_idx:end_time_idx, ret_ep) - EEG.data(chan_idx, start_time_idx:end_time_idx, enc_LD_ep);
                    end
                elseif strcmp(similarity_type, 'LD2FI_alpha')
                    enc_data = mean(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, enc_ep, :), 4);
                    ret_data = mean(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, ret_ep, :), 4);
                elseif strcmp(similarity_type, 'LD2FI_spec')
                    enc_data = permute(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, enc_ep, :), [1, 4, 2, 3]);
                    enc_data = reshape(enc_data, size(enc_data, 1)*size(enc_data, 2), size(enc_data, 3));
                    ret_data = permute(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, ret_ep, :), [1, 4, 2, 3]);
                    ret_data = reshape(ret_data, size(ret_data, 1)*size(ret_data, 2), size(ret_data, 3));
                elseif strcmp(similarity_type, 'LD2FI_freq')
                    enc_data = squeeze(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, enc_ep, :));
                    enc_data = permute(enc_data, [3, 2, 1]);
                    ret_data = squeeze(EEG.tf.db(chan_idx, start_time_idx:end_time_idx, ret_ep, :));
                    ret_data = permute(ret_data, [3, 2, 1]);
                else
                    error('Unknown similarity type');
                end
    
                %Calculate simiarlity
                if strcmp(similarity_type, 'LD2FI_freq')
                    for c = 1:n_chan
                        sim(c, :, :) = corr(enc_data(:, :, c), ret_data(:, :, c));
                    end
                    if match_ids(i, j) == 13
                        [M1, n1] = cummean(sim, M1, n1);
                    elseif match_ids(i, j) == 23
                        [M2, n2] = cummean(sim, M2, n2);
                    elseif match_ids(i, j) == 33
                        [M3, n3] = cummean(sim, M3, n3);
                    elseif match_ids(i, j) == 12
                        [M4, n4] = cummean(sim, M4, n4);
                    elseif match_ids(i, j) == 22
                        [M5, n5] = cummean(sim, M5, n5);
                    elseif match_ids(i, j) == 32
                        [M6, n6] = cummean(sim, M6, n6);
                    elseif match_ids(i, j) == 1
                        [M7, n7] = cummean(sim, M7, n7);
                    end
                else
                    sim_vals(i, j, :, :) = corr(enc_data, ret_data);
                end
    
            end
        end
        
        %%%%% UPDATE STRUCT %%%%%
    
        if s == 1
            sGND.time_pts = EEG.times(start_time_idx:end_time_idx);
            sGND.chanlocs = EEG.chanlocs(chan_idx);
        else
            assert(isequal(sGND.time_pts, EEG.times(start_time_idx:end_time_idx)));
            assert(isequal(sGND.chanlocs, EEG.chanlocs(chan_idx)));
        end

        %Average over subsets of trials for each time point
        sGND.bins = {'POS_id_match', 'NEU_id_match', 'NEG_id_match', 'POS_val_match', 'NEU_val_match', 'NEG_val_match', 'ALL_val_diff'};
        if strcmp(similarity_type, 'LD2FI_freq')
            sGND.bin_counts(s, 1) = n1;
            sGND.avg_sim(:, :, :, 1, s) = M1;
            sGND.bin_counts(s, 2) = n2;
            sGND.avg_sim(:, :, :, 2, s) = M2;
            sGND.bin_counts(s, 3) = n3;
            sGND.avg_sim(:, :, :, 3, s) = M3;
            sGND.bin_counts(s, 4) = n4;
            sGND.avg_sim(:, :, :, 4, s) = M4;
            sGND.bin_counts(s, 5) = n5;
            sGND.avg_sim(:, :, :, 5, s) = M5;
            sGND.bin_counts(s, 6) = n6;
            sGND.avg_sim(:, :, :, 6, s) = M6;
            sGND.bin_counts(s, 7) = n7;
            sGND.avg_sim(:, :, :, 7, s) = M7;
        else
            for t1 = 1:n_time_pts
                for t2 = 1:n_time_pts
                    sim_subset = squeeze(sim_vals(:, :, t1, t2));
                    sGND.bin_counts(s, 1) = sum(match_ids==13, 'all');
                    sGND.avg_sim(t1, t2, 1, s) = mean(sim_subset(match_ids==13), "omitnan");
                    sGND.bin_counts(s, 2) = sum(match_ids==23, 'all');
                    sGND.avg_sim(t1, t2, 2, s) = mean(sim_subset(match_ids==23), "omitnan");
                    sGND.bin_counts(s, 3) = sum(match_ids==33, 'all');
                    sGND.avg_sim(t1, t2, 3, s) = mean(sim_subset(match_ids==33), "omitnan");
                    sGND.bin_counts(s, 4) = sum(match_ids==12, 'all');
                    sGND.avg_sim(t1, t2, 4, s) = mean(sim_subset(match_ids==12), "omitnan");
                    sGND.bin_counts(s, 5) = sum(match_ids==22, 'all');
                    sGND.avg_sim(t1, t2, 5, s) = mean(sim_subset(match_ids==22), "omitnan");
                    sGND.bin_counts(s, 6) = sum(match_ids==32, 'all');
                    sGND.avg_sim(t1, t2, 6, s) = mean(sim_subset(match_ids==32), "omitnan");
                    sGND.bin_counts(s, 7) = sum(match_ids==1, 'all');
                    sGND.avg_sim(t1, t2, 7, s) = mean(sim_subset(match_ids==1), "omitnan");
                end
            end
        end

        %%%%% VIVIDNESS ANALYSES %%%%%

        if strcmp(similarity_type, 'LD2FI_freq')
            continue
        end

        %Find psychopy file
        behav_file = dir(fullfile(main_dir, 'psychopy'));
        behav_file = {behav_file.name};
        behav_file = behav_file(contains(behav_file, '.csv') & contains(behav_file, sub_id));
        assert(isscalar(behav_file));
        behav_file = fullfile(main_dir, 'psychopy', behav_file{1});

        %Import psychopy behavioral data
        behav_data = readtable(behav_file);
        %Get just old retrieval trials
        behav_data = behav_data(~isnan(behav_data{:, 'ret_trials_vividness_rating_response'}), :);
        behav_data = behav_data(strcmp(behav_data{:, 'mem_cond'}, 'old'), :);
        %Check data
        if height(behav_data) ~= 192
            warning('There are not 192 old retrieval trials in the psychopy data for %s', sub_id);
        end
        if strcmp(sub_id, '26_EmoRecap2')
            behav_data = behav_data((end-n_ret_trials+1):end, :);
        elseif strcmp(sub_id, '36_EmoRecap2')
            [behav_idx, eeg_idx] = match_psychopytoeeg(behav_data, EEG, ret_LD_eps);
            behav_data = behav_data(behav_idx, :);
            behav_missing_trial = find(~ismember(1:n_ret_trials, eeg_idx));
            behav_data = [behav_data(1:(behav_missing_trial-1),:); num2cell(NaN(1, width(behav_data))); behav_data(behav_missing_trial:end,:)];
        end
        assert(height(behav_data) == n_ret_trials);

        %Get condition and item match similarity for all retrieval trials
        match_sim = NaN(n_ret_trials, n_time_pts, n_time_pts);
        for ret_t = 1:n_ret_trials

            %For this retrieval trial, find the matching encoding trial
            enc_t = find(mod(abs(match_ids(:, ret_t)), 10) == 3);
            assert(isscalar(enc_t) || isempty(enc_t));

            %Check that valence from EEG data and psychopy data match
            if ~isempty(enc_t)
                switch floor(abs(match_ids(enc_t, ret_t))/10)
                    case 1
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'POS'));
                    case 11
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'POS'));
                    case 2
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'NEU'));
                    case 12
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'NEU'));
                    case 3
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'NEG'));
                    case 13
                        assert(strcmp(behav_data{ret_t, 'valence'}, 'NEG'));
                    otherwise
                        error('Check match ID');
                end
            end

            %Create an array that is just the item match similarity for all
            %usable old retrieval trials
            if ~isempty(enc_t) && match_ids(enc_t, ret_t) > -100
                match_sim(ret_t, :, :) = sim_vals(enc_t, ret_t, :, :);
            end

        end

        %Run ERS ~ vividness regression at each time point combo and save betas
        sGND.beta_bins = {'POS', 'NEU', 'NEG', 'ALL', 'POS_hits', 'NEU_hits', 'NEG_hits', 'ALL_hits', 'POS_binary', 'NEU_binary', 'NEG_binary', 'ALL_binary'};
        vividness_ratings = behav_data{:, 'ret_trials_vividness_rating_response'};
        oldnew = vividness_ratings > 0;
        pos_idx = strcmp('POS', behav_data{:, 'valence'});
        neu_idx = strcmp('NEU', behav_data{:, 'valence'});
        neg_idx = strcmp('NEG', behav_data{:, 'valence'});
        for t1 = 1:n_time_pts
            for t2 = 1:n_time_pts
                ERS = match_sim(:, t1, t2);
                %All trials
                b = linreg(ERS, vividness_ratings, pos_idx);
                sGND.intercepts(t1, t2, 1, s) = b(1);
                sGND.slopes(t1, t2, 1, s) = b(2);
                b = linreg(ERS, vividness_ratings, neu_idx);
                sGND.intercepts(t1, t2, 2, s) = b(1);
                sGND.slopes(t1, t2, 2, s) = b(2);
                b = linreg(ERS, vividness_ratings, neg_idx);
                sGND.intercepts(t1, t2, 3, s) = b(1);
                sGND.slopes(t1, t2, 3, s) = b(2);
                b = linreg(ERS, vividness_ratings);
                sGND.intercepts(t1, t2, 4, s) = b(1);
                sGND.slopes(t1, t2, 4, s) = b(2);
                %Remembered trials
                b = linreg(ERS, vividness_ratings, (pos_idx & oldnew));
                sGND.intercepts(t1, t2, 5, s) = b(1);
                sGND.slopes(t1, t2, 5, s) = b(2);
                b = linreg(ERS, vividness_ratings, (neu_idx & oldnew));
                sGND.intercepts(t1, t2, 6, s) = b(1);
                sGND.slopes(t1, t2, 6, s) = b(2);
                b = linreg(ERS, vividness_ratings, (neg_idx & oldnew));
                sGND.intercepts(t1, t2, 7, s) = b(1);
                sGND.slopes(t1, t2, 7, s) = b(2);
                b = linreg(ERS, vividness_ratings, oldnew);
                sGND.intercepts(t1, t2, 8, s) = b(1);
                sGND.slopes(t1, t2, 8, s) = b(2);
                %Just hits vs. miss
                b = linreg(ERS, oldnew, pos_idx);
                sGND.intercepts(t1, t2, 9, s) = b(1);
                sGND.slopes(t1, t2, 9, s) = b(2);
                b = linreg(ERS, oldnew, neu_idx);
                sGND.intercepts(t1, t2, 10, s) = b(1);
                sGND.slopes(t1, t2, 10, s) = b(2);
                b = linreg(ERS, oldnew, neg_idx);
                sGND.intercepts(t1, t2, 11, s) = b(1);
                sGND.slopes(t1, t2, 11, s) = b(2);
                b = linreg(ERS, oldnew);
                sGND.intercepts(t1, t2, 12, s) = b(1);
                sGND.slopes(t1, t2, 12, s) = b(2);
            end
        end

        %Check that ERS values match previous calculations
        if ~strcmp(sub_id, '13_EmoRecap2') & ~strcmp(sub_id, '36_EmoRecap2')
            assert(all(sGND.avg_sim(:, :, 1, s) - squeeze(mean(match_sim(pos_idx & oldnew, :, :), 1, 'omitnan')) < 1e-6, 'all'));
            assert(all(sGND.avg_sim(:, :, 2, s) - squeeze(mean(match_sim(neu_idx & oldnew, :, :), 1, 'omitnan')) < 1e-6, 'all'));
            assert(all(sGND.avg_sim(:, :, 3, s) - squeeze(mean(match_sim(neg_idx & oldnew, :, :), 1, 'omitnan')) < 1e-6, 'all'));
        end
    
    end
    toc;
    
    %%%%% SAVE RESULTS %%%%%

    if save_results
        sGND_file = fullfile(main_dir, 'stats', 'similarity', 'data', sprintf('similarity_results_%s_wBetas.mat', similarity_type));
        save(sGND_file, 'sGND', '-v7.3');
    end

end

eeglab redraw;
