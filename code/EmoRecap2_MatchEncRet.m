%EmoRecap2: Match trials from encoding and retrieval
%
%Author: Eric Fields
%Version Date: 22 September 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>


%% ANALYSIS PARAMETERS

sub_id = '20_EmoRecap2';

lp_filt_cutoff = 30;
sampling_rate = 128;


%% LOAD & PREP DATA

%Load data
EEG = pop_loadset('filename', [sub_id '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG);

%Low pass filter
EEG  = pop_basicfilter(EEG, 1:32, 'Cutoff', lp_filt_cutoff, 'Design', 'butter', 'Filter', 'lowpass', 'Order',  2, 'RemoveDC', 'off' );
[ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,'setname', [EEG.setname '_LPfilt'],'gui','off');

%Downsample
EEG = pop_resample(EEG, sampling_rate);
EEG.setname = strrep(EEG.setname, ' resampled', '_dsmpl');
[ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET,'setname', EEG.setname,'gui','off');

%Get needed epoch and bin information in a more convenient format
ep_bins = cellfun(@(x) x(1), {EEG.event.bini});
enc_FI_ep = find(ismember(ep_bins, 4:6));
ret_LD_ep = find(ismember(ep_bins, 7:9));
rej_ep = find(EEG.reject.rejmanual);
all_event_epochs = [EEG.EVENTLIST.eventinfo.bepoch];


%% CALCULATE SIMILARITIES

%pre-allocate key arrays
sim_vals = NaN(192, 192, size(EEG.data, 2), size(EEG.data, 2), 'single');
match_ids = NaN(192, 192);

tic;
for i = 1:length(enc_FI_ep)
    for j = 1:length(ret_LD_ep)

        %Get epoch numbers for encoding and retrieval trials
        enc_ep = enc_FI_ep(i);
        ret_ep = ret_LD_ep(j);

        %Find these events in the original event list
        enc_ev = find(enc_ep == all_event_epochs);
        assert(isscalar(enc_ev));
        ret_ev = find(ret_ep == all_event_epochs);
        assert(isscalar(ret_ev));

        %Get valence and unique IDs for these trials
        enc_val = mod(EEG.EVENTLIST.eventinfo(enc_ev).code, 10);
        enc_unique = EEG.EVENTLIST.eventinfo(enc_ev-2).code;
        assert(ismember(enc_val, 1:3)); assert(ismember(enc_unique, 1:96));
        ret_val = mod(EEG.EVENTLIST.eventinfo(ret_ev).code, 10);
        ret_unique = EEG.EVENTLIST.eventinfo(ret_ev-1).code;
        assert(ismember(ret_val, 1:3)); assert(ismember(ret_unique, 1:96));

        %Figure out matching relationship
        %same image = 2; same valence = 1; different valence = 0
        %negative numbers indicate trial was rejected for artifact
        if enc_val == ret_val
            if enc_unique == ret_unique
                match_ids(i, j) = 2;
            else
                match_ids(i, j) = 1;
            end
        else
            match_ids(i, j) = 0;
        end
        if any(enc_ep == rej_ep | ret_ep == rej_ep)
            match_ids(i, j) = match_ids(i, j) * -1;
        end

        %Calculate similarity for all pairwise combinations of time points
        sim_vals(i, j, :, :) = corr(EEG.data(1:30, :, enc_ep), EEG.data(1:30, :, ret_ep));

    end
end
toc;

eeglab redraw;


%% CALCULATE AVERAGES

%Average over subsets of trials for each time point
M_id = NaN(size(EEG.data, 2), size(EEG.data, 2));
M_val_match = NaN(size(EEG.data, 2), size(EEG.data, 2));
M_val_diff = NaN(size(EEG.data, 2), size(EEG.data, 2));
for t1 = 1:size(EEG.data, 2)
    for t2 = 2:size(EEG.data, 2)
        sim_subset = squeeze(sim_vals(:, :, t1, t2));
        M_id(t1, t2) = mean(sim_subset(match_ids==2));
        M_val_match(t1, t2) = mean(sim_subset(match_ids==1));
        M_val_diff(t1, t2) = mean(sim_subset(match_ids==0));
    end
end


%% PLOT RESULTS

%Heatmap properties
color_limits = [-0.3, 0.3];
color_map = turbo;

figure;
h1 = heatmap(round(EEG.times), round(EEG.times), M_id, 'Colormap', color_map, 'ColorLimits', color_limits);
h1.Title = 'Pearson r similarity for matched items';

figure;
h2 = heatmap(round(EEG.times), round(EEG.times), M_val_match, 'Colormap', color_map, 'ColorLimits', color_limits);
h2.Title = 'Pearson r similarity for valence match';

figure;
h3 = heatmap(round(EEG.times), round(EEG.times), M_val_diff, 'Colormap', color_map, 'ColorLimits', color_limits);
h3.Title = 'Pearson r similarity for valence mismatch';

figure;
h4 = heatmap(round(EEG.times), round(EEG.times), M_id - M_val_match, 'Colormap', color_map, 'ColorLimits', color_limits / 0.35);
h4.Title = 'Pearson r similarity for matched - same valence';
