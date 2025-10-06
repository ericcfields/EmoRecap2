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
%                  {default: true}
%
%OUTPUT
% EEG            - EEGLAB EEG struct with tf subfield added
%
%EXAMPLE USAGE
% EEG = get_tf_eeg(EEG, 8:12, 5);
%
%Author: Eric Fields
%Version Date: 18 May 2024


function EEG = get_tf_eeg(EEG, frequencies, wavelet_width, time_wind, report_phase)
    
    if nargin < 4
        time_wind = [EEG.times(1) EEG.times(end)];
    end
    if nargin < 5
        report_phase = true;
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

    for fr = 1:n_freq
        
        %Get frequency
        frequency = frequencies(fr);
        fprintf('Extracting %d Hz\n', frequency);
        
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
    
    %Add to EEG history
    hist_command = sprintf('EEG = get_tf_eeg(EEG, [%s], %d, %d);', ...
                            num2str(frequencies), wavelet_width, report_phase);
    EEG = eeg_hist(EEG, hist_command);
    
end
