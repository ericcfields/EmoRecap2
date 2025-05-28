%Add user flags indicating subsequent memory status for EmoRecap2 ERP
%
%Author: Eric Fields
%Version Date: 27 May 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function EEG = EmoRecap2_add_flags(EEG, main_dir)
    
    warning('on');

    %%%%%% Create a table of encoding trials with encoding and retrieval response %%%%%
    
    %Find image events
    enc_idx = find(ismember([EEG.EVENTLIST.eventinfo.code], 131:133));
    if length(enc_idx) ~= 192
        warning('There should be 192 encoding trials, but there are %d', length(enc_idx));
    end
    ret_idx = find(ismember([EEG.EVENTLIST.eventinfo.code], 161:163));
    if length(ret_idx) ~= 192
        warning('There should be 192 encoding trials, but there are %d', length(ret_idx));
    end

    %Get table of trials with responses
    trial_info = table('Size', [length(enc_idx), 5], 'VariableNames', ["fixation", "LD_enc", "val_rating", "vivid_rating", "ret_ev"], 'VariableTypes', ["double", "double", "double", "double", "double"]);
    trial_info{:, 'fixation'} = [EEG.EVENTLIST.eventinfo(enc_idx-1).code]';
    trial_info{:, 'LD_enc'} = [EEG.EVENTLIST.eventinfo(enc_idx).code]';
    trial_info{:, 'val_rating'} = [EEG.EVENTLIST.eventinfo(enc_idx+3).code]' - 204;

    %Add retrieval info to trial_info table
    ret_fixations = [EEG.EVENTLIST.eventinfo(ret_idx-1).code]';
    ret_LDs = [EEG.EVENTLIST.eventinfo(ret_idx).code]';
    for i = 1:height(trial_info)
        if trial_info{i, 'fixation'} < 1
            trial_info{i, 'vivid_rating'} = NaN;
            trial_info{i, 'ret_ev'} = NaN;
        else
            ret_ev = ret_idx(find((ret_fixations == trial_info{i, 'fixation'}) & (ret_LDs == trial_info{i, 'LD_enc'}+30))); %#ok<FNDSB>
            if isempty(ret_ev)
                warning('No matching retrieval trial for %d %d', trial_info{i, 1}, trial_info{i, 2});
                trial_info{i, 'ret_ev'} = NaN;
                trial_info{i, 'vivid_rating'} = NaN;
            else
                assert(length(ret_ev)==1);
                trial_info{i, 'ret_ev'} = ret_ev;
                trial_info{i, 'vivid_rating'} = EEG.EVENTLIST.eventinfo(ret_ev+2).code-230;
            end
        end
    end

    %%%%% Assign flags to encoding trials based on retrieval response %%%%%

    for i = 1:length(enc_idx)

        %Get encoding event number
        enc_ev = enc_idx(i);
        assert(EEG.EVENTLIST.eventinfo(enc_ev-1).code == trial_info{i, 'fixation'});
        assert(EEG.EVENTLIST.eventinfo(enc_ev).code == trial_info{i, 'LD_enc'});
        assert(EEG.EVENTLIST.eventinfo(enc_ev+1).code == trial_info{i, 'LD_enc'}+10);

        %Get retrieval event number
        ret_ev = trial_info{i, "ret_ev"};
        if ~isnan(ret_ev)
            assert(EEG.EVENTLIST.eventinfo(ret_ev-1).code == trial_info{i, 'fixation'});
            assert(EEG.EVENTLIST.eventinfo(ret_ev).code == trial_info{i, 'LD_enc'}+30);
        end

        %Set code indicating that memory flag has been set
        if ~isnan(trial_info{i, 'vivid_rating'})
            EEG = set_elist_user_flag(EEG, enc_ev, 1, 1);
            EEG = set_elist_user_flag(EEG, enc_ev+1, 1, 1);

            %Set flags based on vividness response
            vivid_rating = trial_info{i, 'vivid_rating'};
            if vivid_rating > 0
                EEG = set_elist_user_flag(EEG, enc_ev, 2, 1);
                EEG = set_elist_user_flag(EEG, enc_ev+1, 2, 1);
            end
            if vivid_rating > 1
                EEG = set_elist_user_flag(EEG, enc_ev, 3, 1);
                EEG = set_elist_user_flag(EEG, enc_ev+1, 3, 1);
            end
            if vivid_rating > 2
                EEG = set_elist_user_flag(EEG, enc_ev, 4, 1);
                EEG = set_elist_user_flag(EEG, enc_ev+1, 4, 1);
            end

        end

        if ~isnan(ret_ev)

            %Set flag indiciting that valence flags have been set
            EEG = set_elist_user_flag(EEG, ret_ev, 1, 1);
    
            %Set flag indicating an accurate valence response
            val_rating = trial_info{i, 'val_rating'};
            switch trial_info{i, 'LD_enc'}
                case 131
                    if val_rating > 0
                        EEG = set_elist_user_flag(EEG, ret_ev, 2, 1);
                    end
                case 132
                    if val_rating >= -1 && val_rating <= 1
                        EEG = set_elist_user_flag(EEG, ret_ev, 2, 1);
                    end
                case 133
                    if val_rating < 0
                        EEG = set_elist_user_flag(EEG, ret_ev, 2, 1);
                    end
            end

        end

    end
    
    %Update EEG.history
    hist_command = sprintf('EEG = EmoRecap2_add_mem_flags(EEG, ''%s'')', main_dir);
    EEG = eeg_hist(EEG, hist_command);

end


function EEG = set_elist_user_flag(EEG, event_num, flag, value)
%Set user flags in ERPLAB's EVENTLIST struct
%
%INPUTS:
% event_num - event indices in EEG.EVENTLIST.eventinfo
% flag      - flag to set for each event in event_num
% value     - value to set the flag (must be 0 or 1) {default: 1}
%
%OUTPUTS:
% EEG       - EEG struct with EVENTLIST use flags updated

    %If no value input, turn flag on
    if nargin < 4
        value = 1;
    end
    
    %Check inputs
    if ~all(ismember(value, [0, 1]))
        error('value input must be 0 or 1')
    end
    if length(value) ~= 1 && length(value) ~= length(even_num)
        error('The value parameter is not the same size as the number of events');
    end
    if length(event_num) ~= length(flag)
        error('Number of events must match number of flags');
    end
    
    %User flags start at flag 9
    flag = flag + 8;
    
    %If setting the flag to the same value for every event, resize value
    %input to match
    if length(value) == 1
        repmat(value, [1, length(event_num)]);
    end
    
    %Loop through events and update flags
    for i = 1:length(event_num)
        ev = event_num(i);
        EEG.EVENTLIST.eventinfo(ev).flag = bitset(EEG.EVENTLIST.eventinfo(ev).flag, flag(i), value(i));
    end
    
end
