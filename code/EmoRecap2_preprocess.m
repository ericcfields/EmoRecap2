%Preprocessing script for EmoRecap2
%
%AUTHOR: Eric Fields
%VERSION DATE: 18 November 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%clear the workspace and close all figures/windows
clearvars; close all; clc;
%make sure warnings are on
warning('on');


%% ***** PARAMETERS *****

%Script defining pre-processing parameters
EmoRecap2_preproc_params;

%String, cell array, or text file giving IDs of subjects to process
%subject_ids = get_subset('preart', [], main_dir);


%% ***** SET-UP *****

%Paths
cd(main_dir)
addpath(fullfile(main_dir, 'code'));

%If subject_ids variable is not defined above, prompt user
if ~exist('subject_ids', 'var') || isempty(subject_ids)
    if exist('sub_id', 'var')
        subject_ids = {sub_id};
    else
        subject_ids = input('Subject ID:  ', 's');
    end
end

%Parse subject ID input
%If subject_ids is a cell array, use as is
if iscell(subject_ids)
    sub_ids = subject_ids;
%If subject_ids is a text file, read lines into cell array
elseif exist(subject_ids, 'file')
    sub_ids = {};
    f_in = fopen(subject_ids);
    while ~feof(f_in)
        sub_ids = [sub_ids fgetl(f_in)]; %#ok<AGROW>
    end
    fclose(f_in);
%If subject_ids is a string (i.e., single subject), convert to cell array
elseif ischar(subject_ids)
    sub_ids = {subject_ids};
else
    error('\nInappropriate value for subject_ids variable\n');
end

%Batch processing report
if length(sub_ids) > 1
    batch_proc = true;
    fprintf('\n\n**********************************************************\n')
    fprintf('\n\nBatch processing %d subjects\n\n', length(sub_ids))
    disp(sub_ids)
    fprintf('\n\n**********************************************************\n')
else
    batch_proc = false;
end

%Create folder structure if it doesn't exist
if ~exist(fullfile(main_dir, 'belist'), 'dir')
    mkdir(fullfile(main_dir, 'belist'));
end
if ~exist(fullfile(main_dir, 'EEGsets'), 'dir')
    mkdir(fullfile(main_dir, 'EEGsets'));
end
if ~exist(fullfile(main_dir, 'ERPsets'), 'dir')
    mkdir(fullfile(main_dir, 'ERPsets'));
end
if ~exist(fullfile(main_dir, 'ICA'), 'dir')
    mkdir(fullfile(main_dir, 'ICA'));
end


%% ***** DATA PROCESSING *****

%Loop through subjects and run all pre-processing steps
for i = 1:length(sub_ids)
    
    sub_id = sub_ids{i};

    %start (or re-start) EEGLAB
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>
    

    %% Import EEG and channel locations

    %Import data or load existing raw set
    if exist(fullfile(main_dir ,'EEGsets', [sub_id '_raw.set']), 'file')

        %Load existing raw set
        fprintf('\nRaw set already exists. Loading %s\n\n', fullfile(main_dir, 'EEGsets', [sub_id '_raw.set']));
        EEG = pop_loadset('filename', [sub_id '_raw.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

    else
        
        %Import data
        EEG = loadcurry(fullfile(main_dir, 'curry', [sub_id, '.cdt']), 'KeepTriggerChannel', 'True', 'CurryLocations', 'True');
        EEG.subject = sub_id;
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, 0, 'setname', sub_id, 'gui', 'off');
        
        %Fix problems in recorded data (e.g., switched electrodes)
        if exist(fullfile(main_dir, 'code', 'fix_raw', sprintf('fix_raw_%s.m', sub_id)), 'file')
            addpath(fullfile(main_dir, 'code', 'fix_raw'));
            run(fullfile(main_dir, 'code', 'fix_raw', sprintf('fix_raw_%s.m', sub_id)));
        end
        
        %Check that the correct number of channels was recorded
        if EEG.nbchan ~= 35
            if batch_proc
                warning('Expected 35 channels; data contains %d. Skipping %s', EEG.nbchan, sub_id);
            else
                eeglab redraw;
                error('Expected 35 channels; data contains %d.', EEG.nbchan);
            end
        end
        
        %Add channel locations
        % EEG = pop_chanedit(EEG, 'lookup', chanlocs_file);
        % [ALLEEG, EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);

        %Save raw data as EEG set
        EEG = pop_saveset(EEG, 'filename', [sub_id '_raw'], 'filepath', fullfile(main_dir, 'EEGsets'));
        [ALLEEG, EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);
        
        %Write file of event code counts
        ec_counts = get_event_code_counts(EEG, fullfile(main_dir, 'belist', [sub_id '_ec_counts.csv']));
        
        %Check triggers for errors
        warning('on');
        if ~(all(ec_counts(1:96, 2) > 2) && all(ec_counts(1:96, 2) < 7))
            warning('Event code counts are not correct for some fixation codes (1-96).');
        end
        if sum(ec_counts(1:96, 2)) ~= 480
            warning('There should be 480 fixation event codes (1-96), but there aren''t.');
        end
        if ~all(ec_counts(131:133, 2) == 64)
            warning('Event code counts for encoding line drawings are not correct.');
        end
        if ~all(ec_counts(141:143, 2) == 64)
            warning('Event code counts for encoding full images are not correct.');
        end
        if ~all(ec_counts(151:153, 2) == 64)
            warning('Event code counts for encoding valence ratings are not correct.');
        end
        if sum(ec_counts(201:207, 2)) ~= 192
            warning('Event code counts for encoding valence ratings responses are not correct.');
        end
        if ~all(ec_counts(161:163, 2) == 64) || ~all(ec_counts(164:166, 2) == 32)
            warning('Event code counts for retrieval line drawings are not correct.');
        end
        if ~all(ec_counts(191:193, 2) == 64) || ~all(ec_counts(194:196, 2) == 32)
            warning('Event code counts for retrieval vividness ratings are not correct.');
        end
        if sum(ec_counts(230:234, 2)) ~= 288
            warning('Event code counts for retrieval vividness responses are not correct.');
        end
    
    end
    
    eeglab redraw; return;
    
    %% Remove Channels
    
    if ~isempty(remove_chans)
        EEG = pop_select(EEG, 'nochannel', remove_chans);
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_rchan'], 'gui', 'off');
    end


    %% Downsample
    
    if resample_rate
        EEG = pop_resample(EEG, resample_rate);
        EEG.setname = EEG.setname(1:end-10); %removes ' resampled' from the end of the setname
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_dsample'], 'gui', 'off');
    end
 
    
    %% Re-reference
    
    %Find numbers of reference channels
    ref_chans_num = find(ismember({EEG.chanlocs.labels}, ref_chans));
    excl_re_ref_num = find(ismember({EEG.chanlocs.labels}, excl_re_ref));

    %Re-reference
    EEG = pop_reref(EEG, ref_chans_num, 'exclude', excl_re_ref_num);
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_ref'], 'gui', 'off');
    
    
    %% Shift event codes
    
    if ec_shift
        EEG  = pop_erplabShiftEventCodes(EEG, 'DisplayEEG', 0, ...
                                         'DisplayFeedback', 'both', 'Eventcodes', 1:255, ...
                                         'Rounding', 'nearest', 'Timeshift', ec_shift);
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_shifted'], 'gui', 'off');
    end
    

    %% Delete breaks and gaps
    
    if gap_thresh
        EEG = pop_erplabDeleteTimeSegments(EEG, 'afterEventcodeBufferMS', gap_buffer, ...
                                           'beforeEventcodeBufferMS', gap_buffer, ...
                                           'displayEEG', 0, 'ignoreBoundary', 0, ...
                                           'ignoreUseType', 'ignore', 'timeThresholdMS', gap_thresh);
        [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_delgaps'], 'gui', 'off');
    end
    

    %% Filtering

    if high_pass
        EEG  = pop_basicfilter(EEG, 1:length(EEG.chanlocs), 'Boundary', boundary_code, ...
                               'Cutoff', high_pass, 'Design', 'butter', 'Filter', 'highpass', ... 
                               'Order', 2, 'RemoveDC', 'on');
    end
    if low_pass
        EEG  = pop_basicfilter(EEG, 1:length(EEG.chanlocs), 'Boundary', boundary_code, ... 
                               'Cutoff', low_pass, 'Design', 'butter', 'Filter', 'lowpass', ... 
                               'Order',  2, 'RemoveDC', 'on');
    end
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_filt'], 'gui', 'off');
    
    
    %% Bin and epoch
    
    %Create event list
    EEG  = pop_creabasiceventlist(EEG, 'AlphanumericCleaning', 'on', 'BoundaryNumeric', {-99}, 'BoundaryString', {'boundary'});
    [ALLEEG, EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
    %Add memory flags to EEG.EVENTLIST
    try
        EEG = EmoRecap2_add_flags(EEG, main_dir);
    catch
        warning('There was a problem adding the memory flags.');
    end
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_elist'], 'gui', 'off');
    EEG = pop_exporteegeventlist(EEG, 'Filename', fullfile(main_dir, 'belist', [sub_id '_eventlist.txt']));
    
    %Assign events to bins
    EEG  = pop_binlister(EEG, 'BDF', bin_desc_file, 'ExportEL', fullfile(main_dir, 'belist', [sub_id '_binlist.txt']), ...
                         'IndexEL', 1, 'SendEL2', 'EEG&Text', 'Voutput', 'EEG');
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_bins'], 'gui', 'off');

    %Epoch the data; do not baseline at this point
    EEG = pop_epochbin(EEG, epoch_time, 'none');
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_be'], 'gui', 'off');

    %Save epoch means, then baseline by the mean of the window used for ICA
    EEG.epoch_means = mean(EEG.data, 2);
    EEG = pop_rmbase(EEG, ICA_time_window);
    [ALLEEG, EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);
    %Double-check that baselining worked
    [~, ica_wind_start_sample] = min(abs(EEG.times - ICA_time_window(1)));
    [~, ica_wind_end_sample]   = min(abs(EEG.times - ICA_time_window(2)));
    assert(max(mean(EEG.data(:, ica_wind_start_sample:ica_wind_end_sample, :), 2), [], 'all') < 1e-2);
    
    %Check bin counts
    warning('on');
    if ~all(EEG.EVENTLIST.trialsperbin(1:9) == 64)
        warning('Bins 1 through 9 should have 64 trials each, but they don''t.');
    end
    if ~all(EEG.EVENTLIST.trialsperbin(10:12) == 32)
        warning('Bins 10 through 12 should have 32 trials each, but they don''t.');
    end
    if ~all(EEG.EVENTLIST.trialsperbin(13:15) == 192)
        warning('Bins 13 through 15 should have 192 trials each, but they don''t.');
    end
    if ~all(EEG.EVENTLIST.trialsperbin(16) == 96)
        warning('Bin 16 should have 96 trials each, but it doesn''t.');
    end
    if ~strcmp(sub_id, '36_EmoRecap2')
        assert(~any(EEG.EVENTLIST.trialsperbin(1:6) - (EEG.EVENTLIST.trialsperbin(17:22) + EEG.EVENTLIST.trialsperbin(29:34)) > 1));
        assert(~any(EEG.EVENTLIST.trialsperbin(1:6) - (EEG.EVENTLIST.trialsperbin(23:28) + EEG.EVENTLIST.trialsperbin(35:40)) > 1));
        assert(~any(EEG.EVENTLIST.trialsperbin(7:12) - (EEG.EVENTLIST.trialsperbin(47:52) + EEG.EVENTLIST.trialsperbin(59:64)) > 1));
        assert(~any(EEG.EVENTLIST.trialsperbin(7:12) - (EEG.EVENTLIST.trialsperbin(53:58) + EEG.EVENTLIST.trialsperbin(65:70)) > 1));
    end
    %Check valence accuracy
    if any((EEG.EVENTLIST.trialsperbin(77:79) ./ EEG.EVENTLIST.trialsperbin(1:3)) < .75)
        warning('Valence accuracy is below 0.75 for at least one condition');
    end
    %Check valence accuracy bins
    if ~strcmp(sub_id, '36_EmoRecap2')
        assert(all(EEG.EVENTLIST.trialsperbin(77:79) == EEG.EVENTLIST.trialsperbin(80:82)));
        assert(~any((EEG.EVENTLIST.trialsperbin(77:79) - EEG.EVENTLIST.trialsperbin(83:85)) > 1));
    end

    %Add ICA weights if they exist
    if exist(fullfile(main_dir, 'ICA', [sub_id '_ICAw.txt']), 'file')
        fprintf('Adding ICA weights from %s\n', fullfile(main_dir, 'ICA', [sub_id '_ICAw.txt']));
        ica_exc_chaninds = readmatrix(fullfile(main_dir, 'ICA', [sub_id, '_exclude_chans.csv']));
        ica_inc_chaninds = find(~ismember(1:length(EEG.chanlocs), ica_exc_chaninds));
        EEG = pop_editset(EEG, 'icachansind', mat2str(ica_inc_chaninds), ... 
                          'icaweights', fullfile(main_dir, 'ICA', [sub_id '_ICAw.txt']), ... 
                          'icasphere', sprintf('eye(%d)', length(ica_inc_chaninds)));
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        %Add ICLabel classifications
        EEG = pop_iclabel(EEG, 'default');
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    end

    
    %% Save pre-artifact rejection EEGset

    EEG = eeg_checkset(EEG);
    EEG = pop_saveset(EEG, 'filename', [sub_id '_preart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);


end

eeglab redraw; 
erplab redraw;
