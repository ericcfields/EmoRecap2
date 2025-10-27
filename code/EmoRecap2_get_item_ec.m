%Given an EEGset and epoch number, return the item-specific event code
%(from the fixation symbol) for the epoch
%
%Author: Eric Fields
%Version Date: 27 October 2025

function [item_ec, ep_ec] = EmoRecap2_get_item_ec(EEG, ep_num)

    %Find time-locking event within epoch
    tl_idx = find(~cell2mat(EEG.epoch(ep_num).eventlatency));
    assert(isscalar(tl_idx));
    
    %Get index for this item in the full eventlist
    el_idx = EEG.epoch(ep_num).eventitem{tl_idx};
    
    %Get the event code for the eopch
    ep_ec = EEG.EVENTLIST.eventinfo(el_idx).code;
    
    %Get the event code form teh fixation symbol
    if ismember(ep_ec, 141:143)
        item_ec = EEG.EVENTLIST.eventinfo(el_idx-2).code;
    elseif ismember(ep_ec, [131:133, 161:166])
        item_ec = EEG.EVENTLIST.eventinfo(el_idx-1).code;
    else
        error('This does not appear to be a line drawing or full image');
    end
    assert(ismember(item_ec, 1:96));

end
