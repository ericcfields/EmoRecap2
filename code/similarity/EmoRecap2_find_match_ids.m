%Find the encoding and retrieval epochs, then find the matching
%relationship for every combination of encoding and retrieval epoch
%
%Author: Eric Fields
%Version Date: 2 October 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function [enc_FI_eps, ret_LD_eps, match_ids, unval_match_ids] = EmoRecap2_find_match_ids(EEG, exclude_rej, exclude_forgotten)
    
    %Set default inputs
    if nargin < 2
        exclude_rej = true;
    end
    if nargin < 3
        exclude_forgotten = true;
    end

    %Find encoding and retrieval epochs
    ep_bins = NaN(1, length(EEG.epoch));
    ep_memory = zeros(1, length(EEG.epoch));
    for ep = 1:length(EEG.epoch)
        [ep_bins(ep), bins] = get_epoch_first_bin(EEG, ep);
        if ismember(bins(1), 1:6) && ismember(bins(1)+28, bins)
            ep_memory(ep) = 1;
        elseif ismember(bins(1), 7:9) && ismember(bins(1)+52, bins)
            ep_memory(ep) = 1;
        end
    end
    assert(~any(isnan(ep_bins)));
    assert(all(ismember(ep_bins, 1:12)));
    enc_FI_eps = find(ismember(ep_bins, 4:6));
    ret_LD_eps = find(ismember(ep_bins, 7:9));
    
    %Find epochs that were rejected for artifact
    rej_ep = find(EEG.reject.rejmanual);
    
    %Get an array of all the event codes in the raw data
    all_event_epochs = [EEG.EVENTLIST.eventinfo.bepoch];
    
    %% FIND MATCH IDS
    
    match_ids = NaN(length(enc_FI_eps), length(ret_LD_eps));
    unval_match_ids = match_ids;
    
    for i = 1:length(enc_FI_eps)
            for j = 1:length(ret_LD_eps)
    
                %Get epoch numbers for encoding and retrieval trials
                enc_ep = enc_FI_eps(i);
                ret_ep = ret_LD_eps(j);
        
                %Find these events in the original event list
                enc_ev = find(enc_ep == all_event_epochs);
                assert(isscalar(enc_ev));
                ret_ev = find(ret_ep == all_event_epochs);
                assert(isscalar(ret_ev));
        
                %Get valence and unique IDs for these trials
                enc_val = mod(EEG.EVENTLIST.eventinfo(enc_ev).code, 10);
                enc_unique = EEG.EVENTLIST.eventinfo(enc_ev-2).code;
                ret_val = mod(EEG.EVENTLIST.eventinfo(ret_ev).code, 10);
                ret_unique = EEG.EVENTLIST.eventinfo(ret_ev-1).code;
                assert(ismember(enc_val, 1:3));
                assert(ismember(ret_val, 1:3)); 
        
                %Figure out matching relationship
                if ~ismember(enc_unique, 1:96) || ~ismember(ret_unique, 1:96)
                    match_ids(i, j) = NaN;
                elseif enc_val == ret_val
                    if enc_unique == ret_unique
                        match_ids(i, j) = 3 + 10*enc_val;
                    else
                        match_ids(i, j) = 2 + 10*enc_val;
                    end
                else
                    match_ids(i, j) = 1;
                end

                %Get match id ignoring valence
                unval_match_ids(i, j) = rem(match_ids(i, j), 10);

                %Mark rejected and forgotten trials
                if exclude_rej
                    if any(enc_ep == rej_ep | ret_ep == rej_ep)
                        match_ids(i, j) = abs(match_ids(i, j)) * -1 - 100;
                        unval_match_ids(i, j) = abs(unval_match_ids(i, j)) * -1 - 100;
                    end
                end
                if exclude_forgotten
                    if ~ep_memory(enc_ep) || ~ep_memory(ret_ep)
                        match_ids(i, j) = abs(match_ids(i, j)) * -1;
                        unval_match_ids(i, j) = abs(unval_match_ids(i, j)) * -1;
                    end
                end
    
            end
    end

    miss_match = sum(sum(abs(unval_match_ids)==3 | abs(unval_match_ids)==103) ~= 1);
    if miss_match
        warning('%d missing matches for %s', miss_match, EEG.subject);
    end
    enc_wrong_unique = sum(all(isnan(match_ids), 2));
    ret_wrong_unique = sum(all(isnan(match_ids)));
    if any(isnan(match_ids), 'all')
        warning('%d missing/incorrect encoding unique event codes for %s', enc_wrong_unique, EEG.subject);
        warning('%d missing/incorrect retrieval unique event codes for %s', ret_wrong_unique, EEG.subject);
    end

end
