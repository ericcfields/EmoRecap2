%Get time frequency decomposition of EEG data using Morlet wavelets
%
%INPUTS
% EEG            - EEGLAB EEG struct
% frequencies    - array of frequencies to compute
% wavelet_width  - number of cycles for each Morlet wavelet
% time_wind      - time window to return time-frequency data for {default:
%                  all time points}
% report_phase   - boolean specifying whether to return phase information;
%                  excluding phase can help when datasets are too large
%                  {default: false}
% db_bsln        - array giving the start time and end time of the baseline
%                  window to use for decibel calculation; if false, decibel
%                  is not calculated; if empty, the entire time window is used
%                  {default: db is not calculated}
%
%OUTPUT
% EEG            - EEGLAB EEG struct with tf subfield added
%
%EXAMPLE USAGE
% EEG = get_tf_eeg(EEG, 8:12, 5);
%
%Author: Eric Fields
%Version Date: 13 October 2025


function EEG = get_tf_eeg(EEG, frequencies, wavelet_width, time_wind, report_phase, db_bsln)
    
    if nargin < 4 || isempty(time_wind)
        time_wind = [EEG.times(1) EEG.times(end)];
    end
    if nargin < 5
        report_phase = false;
    end
    if nargin < 6
        db_bsln = false;
    elseif isempty(db_bsln)
        db_bsln = [min(EEG.times), max(EEG.times)];
    end
    
    %Determine wavelet lengths based on minimum frenquency and width
    wavelet_length = ceil((wavelet_width / min(frequencies)) * 0.75);
    
    %times to return data for
    [~, start_time] = min(abs(EEG.times - time_wind(1)));
    [~, end_time]   = min(abs(EEG.times - time_wind(2)));

    % Some useful numbers
    [n_chan, n_time_pts, n_trials] = size(EEG.data);
    n_freq                         = length(frequencies);
    n_wavelet_time_pts             = length(-wavelet_length:1/EEG.srate:wavelet_length);
    n_convolution                  = n_wavelet_time_pts + n_time_pts - 1;
    half_wavelet_size              = (n_wavelet_time_pts-1)/2;
    
    %Create output struct
    EEG.tf.chans = {EEG.chanlocs.labels};
    EEG.tf.time_pts = EEG.times(start_time:end_time);
    EEG.tf.frequencies = frequencies;
    EEG.tf.power = single(NaN(n_chan, length(EEG.tf.time_pts), n_trials, n_freq));
    if report_phase
        EEG.tf.phase = single(NaN(n_chan, length(EEG.tf.time_pts), n_trials, n_freq));
    else
        EEG.tf.phase = [];
    end

    fprintf('Extracting Hz:');

    for fr = 1:n_freq
        
        %Get frequency
        frequency = frequencies(fr);
        fprintf(' %d', frequency);
        
        %Create wavelet
        [wavelet, gauss_std] = make_morlet(frequency, wavelet_width, wavelet_length, EEG.srate);
        fft_wavelet = fft(wavelet, n_convolution); %frequency domain wavelet
        
        %Convolve wavelet for at each channel for each trial
        for ep = 1:n_trials
            for ch = 1:n_chan
                %Convert data to frequency and convolve with wavelet
                fft_data = fft(squeeze(EEG.data(ch,:,ep)), n_convolution);
                conv_result = ifft(fft_wavelet.*fft_data, n_convolution) * gauss_std;
                %Cut off edges and store result
                tf_data = conv_result(half_wavelet_size+1:end-half_wavelet_size);
                tf_data = tf_data(start_time:end_time);
                EEG.tf.power(ch, :, ep, fr) = single(abs(tf_data).^2);
                if report_phase
                    EEG.tf.phase(ch, :, ep, fr) = single(angle(tf_data));
                end
            end
        end
        
    end

    fprintf('\n');

    %Calculate decibel with given baseline if requested
    if db_bsln
        EEG.tf.baseline = db_bsln;
        [~, bsln_start] = min(abs(EEG.times - db_bsln(1)));
        [~, bsln_end] = min(abs(EEG.times - db_bsln(2)));
        tf_bsln = mean(EEG.tf.power(:, bsln_start:bsln_end, :, :), 2);
        EEG.tf.db = 10 * log10(EEG.tf.power ./ tf_bsln);
    else
        EEG.tf.baseline = [];
        EEG.tf.db = [];
    end
    
    %Add to EEG history
    hist_command = sprintf('EEG = get_tf_eeg(EEG, [%s], %d, %d, [%s]);', ...
                            num2str(frequencies), wavelet_width, report_phase, num2str(db_bsln));
    EEG = eeg_hist(EEG, hist_command);
    
end
