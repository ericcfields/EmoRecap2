%Set CP4 to 0 to make pre-ICA artifact rejection easier
%
%Author: Eric Fields
%Version Date: 10 February 2025

%Copyright (c) 2024, Eric Fields
%All rights reserved.
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

%Set CP4 to 0 at all time points
EEG.data(find(ismember({EEG.chanlocs.labels}, 'CP4')), :) = 0;
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
