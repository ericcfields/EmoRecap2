%Explore the weird noise in 22_EmoRecap2
%
%Author Eric Fields

clearvars; close all;

main_dir = EmoRecap2_main_dir();
sub_id = '22_EmoRecap2';

%start EEGLAB
[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

%Load data
EEG = pop_loadset('filename', [sub_id '_raw.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
[ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);


%% EXPLORE NOISE

%Time window where noise occurs
time_wind = [1876e3, 2189e3];
[~, start_sample] = min(abs(EEG.times - time_wind(1)));
[~, end_sample] = min(abs(EEG.times - time_wind(2)));

%Noise is largest at VEOG
chan_idx = 33;

%Calculate spectral data
win_length = 1024;
[pxx, f] = pwelch(EEG.data(chan_idx, start_sample:end_sample), win_length, win_length/2, 4:100, EEG.srate);

%Plot spectral data and find frequency with largest power
[~, f_idx] = max(pxx);
fprintf('\nMax frequency = %d\n\n', f(f_idx));
figure;
plot(f, pxx);
