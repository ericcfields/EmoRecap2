%Due to computer error, the first 15 trials of the study were repeated for
%22_EmoRecap2
%This script determines which trials need to be rejected so that repeated
%trials are not included in analysis
%
%Author: Eric Fields
%Version Date: 3 October 2025

clearvars; close all;

main_dir = EmoRecap2_main_dir();
sub_id = '22_EmoRecap2';

%Information on repeated trials
rp_unique_ids = [40, 69, 30, 66, 67, 29, 92, 37, 69, 74, 20, 39, 59, 59, 21];
rp_LD_codes = [131, 131, 131, 131, 132, 133, 132, 133, 132, 131, 132, 133, 132, 133, 133];
rp_val_codes = rp_LD_codes - 130;

[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

%Load data
EEG = pop_loadset('filename', [sub_id '_preart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

%Get simple array of all event codes (from raw data)
all_events = [EEG.EVENTLIST.eventinfo.code];

%%%%% Loop through epochs and find the ones that need to be rejected %%%%%

rej_eps = [];
for ep = 1:length(EEG.epoch)

    %Get the event code for this epoch
    ev_idx = EEG.epoch(ep).eventitem;
    ev_code = all_events(ev_idx);
    assert(ismember(ev_code, [131:133, 141:143, 161:166]));

    %Get valence from event code
    ep_val_code = mod(ev_code, 10);

    %Get unique ID from preceding fixation
    if ismember(ev_code, [131:133, 161:166])
        ep_unique_id = all_events(ev_idx-1);
    elseif ismember(ev_code, 141:143)
        ep_unique_id = all_events(ev_idx-2);
    else
        error('Event code is wrong for epoch %d', ep);
    end
    assert(ismember(ep_unique_id, 1:96));

    %Check if valence and unique ID combo match any repeated trials
    for r = 1:length(rp_unique_ids)
        if ep_unique_id == rp_unique_ids(r) && ep_val_code == rp_val_codes(r)
            rej_eps = [rej_eps, ep]; %#ok<AGROW>
            break;
        end
    end

end

%There should be 45 rejected trials: 15 encoding LD, 15 encoding FI, 15
%retrieval LD
assert(length(rej_eps) == 45);
%Repeats include the first 30 epochs (15 trials with LD and FI for each)
assert(all(rej_eps(1:30) == 1:30));
%The next 15 rejeted epochs should be in the first memory block
assert(all(ismember(rej_eps(31:end), 97:168)));

%Create a string of the rejected epochs
rej_eps_str = [sprintf('[1:30, ') sprintf('%d, ', rej_eps(31:end-1)) sprintf('%d]', rej_eps(end))];
assert(isequal(rej_eps, eval(rej_eps_str)));

%Print rej_epochs array
fprintf('\nEpochs to reject for repeats:\n');
fprintf(rej_eps_str);
fprintf('\n');

eeglab redraw;
