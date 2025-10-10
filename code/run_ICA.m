%Run ICA for all subjects with pre-ICA rejection information but no ICA
%weights
%
%Author: Eric Fields
%Version Date: 10 October 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

clearvars; close all;

%% Set-up

%Get main data directory
main_dir = EmoRecap2_main_dir();

%Update paths
cd(main_dir);
addpath(fullfile(main_dir, 'code'));

%Get pre-processing parameters
EmoRecap2_preproc_params;

%Find subjects with pre-ICA rejection but no ICA weights
sub_ids = get_subset('bad_epochs', 'ICA', main_dir);


%% Run ICA

for i = 1:length(sub_ids)
    
    sub_id = sub_ids{i};

    %% Load and prep training set

    %start EEGLAB
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

    %Load preart set
    EEG = pop_loadset('filename', [sub_id '_preart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.subject '_ICAtrain'], 'gui', 'off');
    
    %Re-epoch (to remove time included as a pad for time frequency
    %analysis) and baseline by the mean of the entire epoch
    EEG = pop_epochbin(EEG, ICA_time_window, 'all');
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
    
    %Load bad epochs
    bad_epochs = logical(readmatrix(fullfile(main_dir, 'ICA', [sub_id '_bad_epochs.csv'])));
    
    %Remove bad epochs
    if ~isempty(bad_epochs) && any(bad_epochs)
        assert(length(bad_epochs) == EEG.trials);
        EEG = pop_rejepoch(EEG, bad_epochs, 0);
        [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
        assert(EEG.trials == sum(~bad_epochs));
    end
    
    %Check that there is sufficient data for ICA
    if ((128/EEG.srate) * EEG.pnts * sum(~bad_epochs) < 30 * length(EEG.chanlocs)^2)
        warning('You may not have enough data points for reliable ICA training');
    end
    
    %Exclude chans
    exc_chaninds = readmatrix(fullfile(main_dir, 'ICA', [sub_id, '_exclude_chans.csv']));
    inc_chaninds = find(~ismember(1:length(EEG.chanlocs), exc_chaninds));
    
    %% Run ICA
    
    %ICA algorithm
    tic
    EEG = pop_runica(EEG, 'extended', 1, ... 
                     'maxsteps', 1024, ...
                     'chanind', inc_chaninds, ...
                     'logfile', fullfile(main_dir, 'ICA', [sub_id '_ICA_log.txt']));
    fprintf('\nICA took %.1f minutes.\n\n', toc/60)
    [ALLEEG, EEG, CURRENTSET] = pop_newset(ALLEEG, EEG, CURRENTSET, 'setname', [EEG.setname '_ICA'], 'gui', 'off'); %#ok<ASGLU>

    %Save ICA weights
    pop_expica(EEG, 'weights', fullfile(main_dir, 'ICA', [sub_id '_ICAw.txt']));
    
    %% Add weights to preart set

    %Load preart set
    EEG = pop_loadset('filename', [sub_id '_preart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

    %Import ICA weights
    EEG = pop_editset(EEG, 'icachansind', 'ALLEEG(end-1).icachansind', 'icaweights', 'ALLEEG(end-1).icaweights', 'icasphere', 'ALLEEG(end-1).icasphere');
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

    %Add ICLabel classifications
    EEG = pop_iclabel(EEG, 'default');
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);

    %Save pre-artifact rejection EEGset
    EEG = eeg_checkset(EEG);
    EEG = pop_saveset(EEG, 'filename', [sub_id '_preart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG] = eeg_store(ALLEEG, EEG, CURRENTSET);

    %Create an output table with IC label classifications
    iclabel_table = array2table(EEG.etc.ic_classification.ICLabel.classifications, 'VariableNames', EEG.etc.ic_classification.ICLabel.classes);
    iclabel_table = addvars(iclabel_table, (1:size(EEG.etc.ic_classification.ICLabel.classifications, 1))', 'Before', 'Brain');
    iclabel_table = renamevars(iclabel_table, 'Var1', 'IC');
    iclabel_table = addvars(iclabel_table, NaN(size(EEG.etc.ic_classification.ICLabel.classifications, 1), 1), 'Before', 'Brain');
    iclabel_table = renamevars(iclabel_table, 'Var2', 'remove');
    writetable(iclabel_table, fullfile(main_dir, 'ICA', [sub_id '_ICLabel_classifications.csv']));
    
end

eeglab redraw;
