%For data with missing event codes, match the events that appear in the EEG
%to the PsychoPy data
%
%Author: Eric Fields
%Version Date: 25 September 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function [behav_idx, eeg_idx] = match_psychopytoeeg(behav_data, EEG, ret_LD_eps)

    %Get an array of all the event codes in the raw data
    all_event_epochs = [EEG.EVENTLIST.eventinfo.bepoch];
    
    behav_idx = [];
    eeg_idx = [];
    for i = 1:length(ret_LD_eps)
    
        ep = ret_LD_eps(i);
    
        %Find epoch in original event list
        ep_ev = find(ep == all_event_epochs);
    
        %Get valence and unique IDs for these trials
        val = mod(EEG.EVENTLIST.eventinfo(ep_ev).code, 10);
        ep_ec = EEG.EVENTLIST.eventinfo(ep_ev).code;
        ep_unique = EEG.EVENTLIST.eventinfo(ep_ev-1).code;
    
        %Find this trial in the behavioral data
        behav_trial = find((behav_data{:, 'LD_code'} == ep_ec) & (behav_data{:, 'unique_id'} == ep_unique));
        
        %Add to indices to use
        if isscalar(behav_trial)
            behav_idx = [behav_idx behav_trial]; %#ok<AGROW>
            eeg_idx = [eeg_idx, i]; %#ok<AGROW>
        else
            assert(isempty(behav_trial))
        end
    
    end

end
