%Get the bins for a given epoch in an EEGLAB dataset with ERPLAB bin
%and epoching
%
%Author: Eric Fields
%Version Date: 31 October 2025
%
%INPUTS
% EEG    - An EEGLAB EEG struct with ERPLAB bin and epoching
% ep_num - epoch number (in EEG.epoch)
%
%OUTPUT
% bin - bin number for the first bin this epoch is part of
% bins - all bins for this epoch

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function [bin, bins] = get_epoch_first_bin(EEG, ep_num)
    tl_idx = cell2mat(EEG.epoch(ep_num).eventlatency) == 0;
    bins = EEG.epoch(ep_num).eventbini{tl_idx};
    bin = bins(1);
end
