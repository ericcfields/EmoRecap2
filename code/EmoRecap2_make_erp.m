%Create an ERPset from a postart EEGset for EmoRecap2
%
%If an EEGset is currently loaded, this script will create ERPs from the
%current EEGset.
%If no EEGset is loaded, it will ask for a subject ID, load the
%postart EEGset, and creates ERPs from this set.
%
%Author: Eric Fields
%Version Date: 20 April 2025

%Copyright (c) 2024, Eric Fields
%All rights reserved.
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% Paremeters and Set-up

%Half-amplitude cutoff of filter for viewing ERP data
lp_cutoff = 20;

%Get main data directory
if ~exist('main_dir', 'var')
    main_dir = EmoRecap2_main_dir();
end

%If batch_proc variable is not set, we aren't batch processing
if ~exist('batch_proc', 'var')
    batch_proc = false;
end


%% Import EEG data (if necessary)

%Get subject ID
if ~exist('EEG', 'var') && ~batch_proc

    %Get subject ID
    sub_id = input('\nSubject ID:  ', 's');

    %start EEGLAB
    [ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab; %#ok<ASGLU>

    %Load post-artifact rejection dataset
    EEG = pop_loadset('filename', [sub_id '_postart.set'], 'filepath', fullfile(main_dir, 'EEGsets'));
    [ALLEEG, EEG, CURRENTSET] = eeg_store(ALLEEG, EEG, 0);

end


%% Make ERP

%Create ERP
ERP = pop_averager(ALLEEG, 'Criterion', 'good', ...
                   'DQ_custom_wins', 0, 'DQ_flag', 1, 'DQ_preavg_txt', 0, ...
                   'DSindex', CURRENTSET, 'ExcludeBoundary', 'on', 'SEM', 'on');
if isempty(ALLERP)
    ALLERP = ERP;
    CURRENTERP = 1;
else
    CURRENTERP = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
end

%Add bins
%[ALLERP, ERP, CURRENTERP] = EmCon_add_bins(ALLERP, ERP, CURRENTERP);

%Save ERP
if batch_proc
    erp_overwrite_warn = 'off'; %#ok<UNRCH>
else
    erp_overwrite_warn = 'on';
end
ERP = pop_savemyerp(ERP, 'erpname', sub_id, 'filename', [sub_id '.erp'], ...
                    'filepath', fullfile(main_dir, 'ERPsets'), 'Warning', erp_overwrite_warn);
ALLERP(CURRENTERP) = ERP;


%% Create filtered set for viewing

if ~batch_proc
    orig_chans = find(~strcmp({ERP.chanlocs.labels}, 'blink'));
    ERP = pop_filterp(ERP, orig_chans, 'Cutoff', lp_cutoff, 'Design', 'butter', 'Filter', 'lowpass', 'Order', 2);
    ERP.erpname = sprintf('%s_%dHzLP', ERP.erpname, lp_cutoff);
    ERP.filename = ''; ERP.filepath = '';
    CURRENTERP = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
end


%% Plot for quality check

if ~batch_proc
    ERP = pop_ploterps(ERP, 4:6, 1:32, 'AutoYlim', 'on', 'Axsize', [0.05, 0.08], ... 
                       'BinNum', 'on', 'Blc', '-200   -1', 'Box', [6, 6], 'ChLabel', 'on', ... 
                       'FontSizeChan', 10, 'FontSizeLeg', 12, 'FontSizeTicks',  10, ... 
                       'LegPos', 'bottom', 'Linespec', {'b-', 'k-', 'r-'}, 'LineWidth', 1, ... 
                       'Maximize', 'on', 'Position', [103.714, 15.9048, 106.857, 31.9048], ... 
                       'Style', 'Classic', 'Tag', 'ERP_figure', 'Transparency',  0, ... 
                       'xscale', [-200.0, 1000.0, -200:200:1000], 'YDir', 'reverse');
end


%% Add Bins

function [ALLERP, ERP, CURRENTERP] = EmoRecap2_add_bins(ALLERP, ERP, CURRENTERP)
    
    %Add difference waves
    %TO DO

    %Add main effect waves
    %TO DO
    
    %Update ALLERP
    ALLERP(CURRENTERP) = ERP;

end
