%Update event codes for changes that were made after running this pilot participant
%
%Author: Eric Fields
%Version Date: 8 October 2024

%Copyright (c) 2024, Eric Fields
%All rights reserved.
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

for ev = 1:length(EEG.event)

    %Update valence rating from 5 point scale to 7 point scale
    if EEG.event(ev).type == 203
        EEG.event(ev).type = 204;
    elseif EEG.event(ev).type == 204
        EEG.event(ev).type = 206;
    elseif EEG.event(ev).type == 205
        EEG.event(ev).type = 207;
    end

    %Change event codes for vividness rating from 231-234 to 230-233
    if EEG.event(ev).type > 230 && EEG.event(ev).type < 235
        EEG.event(ev).type = EEG.event(ev).type - 1;
    end

end

[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
