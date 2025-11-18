%Artifact rejection script for EmoRecap2
%
%AUTHOR: Eric Fields
%VERSION DATE: 10 October 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

%See arf_readme.md for instructions for using this script.


%% ************************************************************************
%*****************************  PARAMETERS  *******************************
%**************************************************************************

%Some parameters
main_dir = EmoRecap2_main_dir();
EmoRecap2_preproc_params;
num_chans = length(EEG.chanlocs);
EEGchans = 1:(num_chans-2);
art_chan_low_pass = 15;

%Independent components to remove from data (if none, ICrej = false)
ICrej = [1, 4, 11, 13, 15];
blink_corr = true; %true if one or more rejected ICs represent blinks

%Electrodes to interpolate
interpolate_electrodes = {};

%Time window in which to detect artifacts for each epoch
rej_window = [-500, 1800]; %must be smaller than or equal to epoch specified in preprocessing file.

%Blink detection
%(Implemented as peak to peak amplitude on a filtered version of VEOG not corrected by ICA)
%Flag 2
blink_detection_chan = 'VEOG';
blink_thresh     = 75;
blink_windowsize = 200;
blink_windowstep = 25;

%Step-like artifacts for all channels
%Flag 3
step_thresh      = 50;
step_windowsize  = 300;
step_windowstep  = 25;
step_chans = 1:num_chans;

%Peak to peak amplitude for all channels
%Flag 4
ppa_thresh       = 350;
ppa_windowsize   = 200;
ppa_windowstep   = 25;
ppa_chans = 1:num_chans;

%Step-based drift detection
%Flag 5
drift_thresh     = 50;
drift_windowsize = 1000;
drift_windowstep = 50;
drift_chans = 1:num_chans;

%Epoch numbers for trials that need to be manually rejected
%Flag 6 
%This should generally be used to remove trials with technical problems, not for artifact
%Examples:
% manual_reject = []; %no manual rejections
% manual_reject = [1, 600]; %manually reject epochs 1 and 600
% manual_reject = [1, 20:43, 201]; %manually reject epochs, 1, 20 through 43, and 201
manual_reject = 45; %cannot baseline due to missing trigger for previous event

%Epoch numbers for trials that should be protected from artifact rejection
%YOU PROBABLY DON'T WANT TO DO THIS!
%Syntax as above
manual_unreject = [];

%Run artifact correction and rejection
EmoRecap2_art_corr_detect;
