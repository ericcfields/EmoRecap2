%Create Morlet wavelet
%
%INPUTS
% frequency    - peak frequency of wavelet
% wav_width    - number of cycles in wavelet
% wav_length   - half length of the wavelet in seconds (i.e., number of
%                seconds on each side of 0)
% srate        - sampling rate
% plot_wavelet - if true, plot gaussian, sin wave, and wavelet
%
%OUTPUTS
% wavelet      - the Morelet wavelet
% guass_var    - variance of the gaussian component
%
%Author: Eric Fields
%Version Date: 17 May 2024

%Copyright (c) 2024, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


function [wavelet, gauss_std] = make_morlet(frequency, wav_width, wav_length, srate, plot_wavelet)
    
    %Do not plot by default
    if nargin  < 5
        plot_wavelet = false;
    end

    %Make sure wavelet length is long enough
    if (wav_width/frequency)/2 > wav_length
        warning('Your wavelet length may not be long enough to encompass the full wavelet.');
    end

    %Define time points in wavelet
    wavelet_time_pts = -wav_length:1/srate:wav_length;
    if mod(wavelet_time_pts, 2) ~= 1
        warning('You should choose a wavelet length and sampling rate that produce an uneven number of times points');
    end

    %Create gaussian
    gauss_std = wav_width/(2*pi*frequency);
    gauss_var = gauss_std^2;
    gaussian_comp = exp((-wavelet_time_pts.^2) ./ (2*gauss_var));

    %Create sin wave
    sin_comp = exp(2*1i*pi*frequency.*wavelet_time_pts);

    %Scaling factor
    scale_factor = 1 / ((gauss_std*sqrt(pi))^0.5);

    %Create wavelet
    wavelet = scale_factor * (sin_comp .* gaussian_comp);

    %Check wavelet construction
    if plot_wavelet
        figure;
        subplot(3, 1, 1);
        plot(wavelet_time_pts, gaussian_comp);
        subplot(3, 1, 2);
        plot(wavelet_time_pts, real(sin_comp));
        subplot(3, 1, 3);
        plot(wavelet_time_pts, real(wavelet));
    end

end
