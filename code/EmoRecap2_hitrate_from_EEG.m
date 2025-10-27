%Calculate hit rate and false alarm rate just from the EEG
%
%Author: Eric Fields
%Version Date: 25 October 2025

clearvars; close all;

%Study-specific parameters
main_dir = EmoRecap2_main_dir();

%Find all subjecst with an artifact corrected EEGset
sub_ids = get_subset('postart', [], main_dir);


LD_enc_HR = NaN(length(sub_ids), 3);
FI_enc_HR = NaN(length(sub_ids), 3);
LD_ret_HR = NaN(length(sub_ids), 3);
for s = 1:length(sub_ids)
    
    sub_id = sub_ids{s};
    
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

    %Load post-art dataset
    EEG = pop_loadset('filename',[sub_id '_postart.set'], ...
                      'filepath',fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

    LD_enc_HR(s, :) = EEG.EVENTLIST.trialsperbin(29:31) ./ EEG.EVENTLIST.trialsperbin(1:3);
    FI_enc_HR(s, :) = EEG.EVENTLIST.trialsperbin(32:34) ./ EEG.EVENTLIST.trialsperbin(4:6);
    LD_ret_HR(s, :) = EEG.EVENTLIST.trialsperbin(59:61) ./ EEG.EVENTLIST.trialsperbin(7:9);

    if ~isequal(LD_enc_HR(s, :), FI_enc_HR(s, :))
        fprintf('\n%s: Hit rate for enc LD and enc FI don''t match\n', sub_id);
        return;
    end
    if ~isequal(LD_enc_HR(s, :), LD_ret_HR(s, :))
        fprintf('\n%s: Hit rate for enc LD and ret LD don''t match\n', sub_id);
        return;
    end

end