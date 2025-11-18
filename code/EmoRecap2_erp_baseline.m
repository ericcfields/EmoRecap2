%Apply baselining for EmoRecap2 ERPs
%For encoding full images, use the period before the line drawing as the
%baseline; otherwise baseline normally
%
%Author: Eric Fields
%Version Date: 18 November 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function EEG = EmoRecap2_erp_baseline(EEG, bsln_window)

    %Restore to unbaselined data by re-baselining data to the mean of the
    %entire epoch and then adding epoch means back to the data
    EEG = pop_rmbase(EEG, []);
    assert(max(mean(EEG.data, 2), [], 'all') < 1e-2);
    EEG.data(1:size(EEG.epoch_means, 1), :, :) = EEG.data(1:size(EEG.epoch_means, 1), :, :) + EEG.epoch_means;

    %Get sample indices for the baseline period
    [~, start_sample] = min(abs(EEG.times - bsln_window(1)));
    [~, end_sample]   = min(abs(EEG.times - bsln_window(2)));

    for ep = 1:length(EEG.epoch)

        %Get epoch type
        tl_idx = cell2mat(EEG.epoch(ep).eventlatency) == 0;
        bins = EEG.epoch(ep).eventbini{tl_idx};
        bin = bins(1);

        %Calculate mean of the baseline period
        if ismember(bin, 4:6)
            prev_tl_idx = cell2mat(EEG.epoch(ep-1).eventlatency) == 0;
            prev_bins = EEG.epoch(ep-1).eventbini{prev_tl_idx};
            prev_bin = prev_bins(1);
            if ~ismember(prev_bin, 1:3)
                warning('Cannot baseline epoch %d', ep);
                M_bsln = zeros(EEG.nbchan, 1);
            else
                M_bsln = mean(EEG.data(:, start_sample:end_sample, ep-1), 2);
            end
        else
            M_bsln = mean(EEG.data(:, start_sample:end_sample, ep), 2);
        end

        %Subtract baseline
        EEG.data(:, :, ep) = EEG.data(:, :, ep) - M_bsln;

    end

end
