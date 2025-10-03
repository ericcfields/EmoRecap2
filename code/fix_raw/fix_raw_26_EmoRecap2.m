%Some unusual large events appear in the data for 26_EmoRecap2 that cause
%problems in processing
%
%Author: Eric Fields
%Version Date: 3 October 2025

%Delete suprious events
EEG.event = EEG.event([EEG.event.type] <= 255);
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, CURRENTSET);
