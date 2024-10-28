%Update event codes for changes that were made after running this pilot participant
%
%Author: Eric Fields
%Version Date: 21 October 2024

%Copyright (c) 2024, Eric Fields
%All rights reserved.
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

%Confirm that 200-206 was used for valence rating response codes
ec = get_event_code_counts(EEG);
assert(all(ec(200:206, 2) > 0));
assert(ec(200, 2) ~= 0);
assert(ec(207, 2) == 0);

%Update valence codes to 201-207
for ev = 1:length(EEG.event)
    if EEG.event(ev).type >= 200 && EEG.event(ev).type <= 206
        EEG.event(ev).type = EEG.event(ev).type + 1;
    end
end

%Check that change is made
ec = get_event_code_counts(EEG);
assert(ec(200, 2) == 0);
assert(all(ec(201:207, 2) > 0));

[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
