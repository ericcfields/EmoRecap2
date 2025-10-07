%Processing parameters for EmoRecap2
%
%Author: Eric Fields
%Version Date: 7 October 2025

%Copyright (c) 2024, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

%Get main data directory
main_dir = EmoRecap2_main_dir();

%Channel locations information
% chanlocs_file = fullfile(fileparts(which('eeglab.m')), 'plugins/dipfit5.1/standard_BESA/standard-10-5-cap385.elp');

%Channels to remove immediately after import 
%(set to empty cell array to keep all chanels)
remove_chans = {'TRIGGER'};

%New sampling rate 
%(set to false if you do not want to resample)
resample_rate = false;

%Reference electrodes
ref_chans = {'M1', 'M2'};
excl_re_ref = {'VEOG', 'HEOG'}; %bipolar channels

%Event code shift
%(set to false if no shift is needed)
ec_shift = false;

%Code used to denote boundary events
boundary_code = 'boundary';

%Minimum gap size (in ms) for deleting gaps/breaks and buffer to leave on each side
%set gap_thresh = false to leave all data
gap_thresh = 30e3;
gap_buffer = 20e3;

%Filtering for continuous data
%High-pass filters should be applied here; low pass filters can be applied later
high_pass = 0.1;
low_pass  = false;

%Epoch information
epoch_time        = [-2000, 3350];
ICA_time_window   = [-200, 1850];
erp_baseline_time = [-200 -1];
tf_baseline_time  = [-500, -200];

%Bin descriptor file
bin_desc_file = fullfile(main_dir, 'code', 'EmoRecap2_bin_desc.txt');
