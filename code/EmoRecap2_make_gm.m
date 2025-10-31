%Make ERP grand mean from usable subjects for EmoRecap2
%
%Author: Eric Fields
%Version Date: 10 October 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% SET-UP

clearvars; close all;

%Full path for data directory and relevant files
main_dir = EmoRecap2_main_dir();

%Usability status from data log to include in ERPs
use_status = {'YES', 'PROBABLY', 'MAYBE'};

%Low pass filter to use for viewing
lp_filt = 30;

%Delete current GM files and lists
cd(fullfile(main_dir, 'ERPsets', 'GM'))
delete *.erp
delete EmoRecap2_GM_list.txt
% delete *.txt
cd(main_dir);


%% MAKE GM LISTS

%Get array of usable subjects
data_log = readcell(fullfile(main_dir, 'EmoRecap2_EEG_DataLog.xlsx'));
data_log = data_log(cellfun(@ischar, data_log(:, 3)), :);
usable_subs = data_log(ismember(data_log(:,3), use_status));

%Create text file of usable ERPsets
gm_list_file = fullfile(main_dir, 'ERPsets', 'GM', 'EmoRecap2_GM_list.txt');
f_gm = fopen(gm_list_file, 'wt');
for i = 1:length(usable_subs)
    sub_id = usable_subs{i};
    fprintf(f_gm, '%s\\ERPsets\\%s.erp\n', main_dir, sub_id);
end
fclose(f_gm);


%% MAKE GM ERPSETS

subset = {''};

[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;

for i = 1:length(subset)
    
    sub_list = fullfile(main_dir, 'ERPsets', 'GM', sprintf('EmoRecap2_gm_list%s.txt', subset{i}));

    %Create GM ERP for AGAT
    ERP = pop_gaverager(sub_list, 'Criterion', 25, 'DQ_flag', 1, 'Weighted', 'on', 'SEM', 'on');
    ERP.subject = '';
    ALLERP = ERP; 
    CURRENTERP = 1;
    ERP = pop_savemyerp(ERP, 'erpname', sprintf('EmoRecap2_GM%s_%dsubs_WEIGHTED', subset{i}, length(ERP.workfiles)), ...
                        'filename', sprintf('EmoRecap2_GM%s_%dsubs_WEIGHTED.erp', subset{i}, length(ERP.workfiles)), ... 
                        'filepath', fullfile(main_dir, 'ERPsets', 'GM'), 'Warning', 'on');
    ALLERP(CURRENTERP) = ERP;

    %Average usable ERPsets
    ERP = pop_gaverager(sub_list, 'Criterion', 25, 'ExcludeNullBin', 'on', 'SEM', 'on', 'Weighted', 'off', 'DQ_flag', 1);
    ERP.subject = '';
    CURRENTERP = CURRENTERP + 1;
    ALLERP(CURRENTERP) = ERP;
    
end
                
eeglab redraw; erplab redraw;


%% ADD MAIN EFFECT AND DIFFERENCE BINS

%Main effect bins
%TO DO

%Difference wave bins
%TO DO

%Save GM ERP
ERP = pop_savemyerp(ERP, ...
                    'erpname', sprintf('EmoRecap2_GM%s_%dsubs', subset{i}, length(ERP.workfiles)), ...
                    'filename', sprintf('EmoRecap2_GM%s_%dsubs.erp', subset{i}, length(ERP.workfiles)), ... 
                    'filepath', fullfile(main_dir, 'ERPsets', 'GM'), 'Warning', 'on');
ALLERP(CURRENTERP) = ERP;

eeglab redraw; erplab redraw;


%% CREATE FILTERED ERPSET

%Create filtered ERPset
ERP = pop_filterp(ERP, 1:32, 'Cutoff', lp_filt, 'Design', 'butter', 'Filter', 'lowpass', 'Order', 2);
ERP.erpname = [ERP.erpname sprintf('_%dHzLP', lp_filt)];
ERP.filename = ''; ERP.filepath = '';
CURRENTERP = CURRENTERP + 1;
ALLERP(CURRENTERP) = ERP;

%Save filtered set
ERP = pop_savemyerp(ERP, ...
                    'erpname', sprintf('EmoRecap2_GM%s_%dsubs_%dHz', subset{i}, length(ERP.workfiles), lp_filt), ...
                    'filename', sprintf('EmoRecap2_GM%s_%dsubs_%dHz.erp', subset{i}, length(ERP.workfiles), lp_filt), ... 
                    'filepath', fullfile(main_dir, 'ERPsets', 'GM'), 'Warning', 'on');
ALLERP(CURRENTERP) = ERP;

eeglab redraw; erplab redraw;
