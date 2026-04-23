%Make ERP figures for EmoRecap2 manuscript
%
%Author: Eric Fields
%Version Date: 22 April 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause


%% SET-UP

clearvars; close all;

[ALLEEG, EEG, CURRENTSET, ALLCOM] = eeglab;

main_dir = EmoRecap2_main_dir();
gm_dir = fullfile(main_dir, 'ERPsets', 'GM');

%Load GM file
ERP = pop_loaderp('filename', 'EmoRecap2_GM_34subs.erp', 'filepath', gm_dir);
ALLERP = ERP;
CURRENTERP = 1;

%Add difference wave bins
ERP = pop_binoperator(ERP, {'b131 = b1 - b2 label diff_LD_enc_POS-NEU', ...
                            'b132 = b3 - b2 label diff_LD_enc_NEG-NEU', ...
                            'b133 = b3 - b1 label diff_LD_enc_NEG-POS', ...
                            'b134 = b4 - b5 label diff_FI_enc_POS-NEU', ...
                            'b135 = b6 - b5 label diff_FI_enc_NEG-NEU', ...
                            'b136 = b6 - b4 label diff_FI_enc_NEG-POS', ...
                            'b137 = b7 - b8 label diff_LD_ret_old_POS-NEU', ...
                            'b138 = b9 - b8 label diff_LD_ret_old_NEG-NEU', ...
                            'b139 = b9 - b7 label diff_LD_ret_old_NEG-POS', ...
                            'b140 = b10 - b11 label diff_LD_ret_new_POS-NEU', ...
                            'b141 = b12 - b11 label diff_LD_ret_new_NEG-NEU', ...
                            'b142 = b12 - b10 label diff_LD_ret_new_NEG-POS', ...
                            'b143 = b15 - b16 label diff_Old-New', ...
                            'b144 = (b7+b8+b9)/3 label main_LD_ret_old', ...
                            'b145 = (b10+b11+b12)/3 label main_LD_ret_new', ...
                            'b146 = b144 - b145 label diff_main_LD_ret_old-new'});
ERP = pop_savemyerp(ERP, 'erpname', 'EmoRecap2_GM_34subs', 'filename', 'EmoRecap2_GM_34subs.erp', 'filepath', gm_dir);
ALLERP(CURRENTERP) = ERP;

%Filter
ERP = pop_filterp(ERP, 1:32, 'binArray', 1:ERP.nbin, 'Cutoff', 30, 'Design', 'butter', 'Filter', 'lowpass', 'Order', 2);
ERP = pop_savemyerp(ERP, 'erpname', 'EmoRecap2_GM_34subs_30Hz', 'filename', 'EmoRecap2_GM_34subs_30Hz.erp', 'filepath', gm_dir);
CURRENTERP = CURRENTERP + 1;
ALLERP(CURRENTERP) = ERP;

eeglab redraw; erplab redraw;


%% PLOT


