%Calculate hit rate and from EEG data and make sure it (more or less)
%matches calculations from PsychoPy
%
%Author: Eric Fields
%Version Date: 29 October 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();

%Find all subjects with an artifact corrected EEGset
sub_ids = get_subset('postart', [], main_dir);

mem_data = table;
for s = 1:length(sub_ids)
    
    sub_id = sub_ids{s};
    
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

    %Load post-art dataset
    EEG = pop_loadset('filename',[sub_id '_postart.set'], ...
                      'filepath',fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

    %Calculte hit rates
    mem_data{sub_id, ["LD_enc_HR_POS", "LD_enc_HR_NEU", "LD_enc_HR_NEG"]} = EEG.EVENTLIST.trialsperbin(29:31) ./ EEG.EVENTLIST.trialsperbin(1:3);
    mem_data{sub_id, ["FI_enc_HR_POS", "FI_enc_HR_NEU", "FI_enc_HR_NEG"]} = EEG.EVENTLIST.trialsperbin(32:34) ./ EEG.EVENTLIST.trialsperbin(4:6);
    mem_data{sub_id, ["LD_ret_HR_POS", "LD_ret_HR_NEU", "LD_ret_HR_NEG"]} = EEG.EVENTLIST.trialsperbin(59:61) ./ EEG.EVENTLIST.trialsperbin(7:9);
    
end

%Check that hit rate matches
assert(all(all([mem_data{:, 1:3}] - [mem_data{:, 4:6}] == 0)));
fprintf('Max difference in hit rates calculated from encoding and retrieval = %.3f\n', max(max([mem_data{:, 1:3}] - [mem_data{:, 7:9}])))


%% COMPARE TO PSYCHOPY

pp_mem_data = readtable(fullfile(main_dir, 'stats', 'EmoRecap2_behav_subavg_wide.csv'), ReadRowNames=true);

overlap_subs = intersect(pp_mem_data.Properties.RowNames, mem_data.Properties.RowNames);

fprintf('Max difference in hit rates from ret LD EEG and from psychopy = %.3f\n', max(max([mem_data{overlap_subs, 7:9}] - [pp_mem_data{overlap_subs, [21, 20, 19]}])))