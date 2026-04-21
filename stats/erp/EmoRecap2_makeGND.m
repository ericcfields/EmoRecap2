%Make GND variable & file for EmoRecap2
%
%Author: Eric Fields
%Version Date: 8 November 2024

clearvars; close all;

%Start/clear EEGLAB
[~, ~, ~, ~] = eeglab;

main_dir = EmoRecap2_main_dir();
mua_dir = fullfile(main_dir, 'stats', 'erp');

%Get array of usable subjects
use_status = {'YES', 'PROBABLY', 'MAYBE'};
data_log = readcell(fullfile(main_dir, 'EmoRecap2_EEG_DataLog.xlsx'));
data_log = data_log(cellfun(@ischar, data_log(:, 3)), :);
usable_subs = data_log(ismember(data_log(:,3), use_status));
sub_files = cellfun(@(x) [fullfile(main_dir, 'ERPsets', x) '.erp'], usable_subs, 'UniformOutput', false);


%% Filter and strip impedance values

lp_thresh = 10;
overwrite = false;

for i =  1:length(sub_files)

    %Load ERP
    sub_file = sub_files{i};
    [erp_dir, sub_id] = fileparts(sub_file);

    %Skip existing filtered sets
    filt_setname = sprintf('%s_%dHzLP.erp', sub_id, lp_thresh);
    if exist(fullfile(erp_dir, filt_setname), 'file') && ~overwrite
        fprintf('\n%s already exists (skipping)\n', filt_setname);
        continue;
    end

    %Start/clear EEGLAB
    [~, ~, ~, ~] = eeglab;
    
    fprintf('\nCreating %s\n', filt_setname);

    %Load ERP
    ERP = pop_loaderp('filename', [sub_id '.erp'], 'filepath', erp_dir);

    %Filter ERP
    ERP = pop_filterp(ERP, 1:32, 'Cutoff', lp_thresh, 'Design', 'butter', 'Filter', 'lowpass', 'Order', 2);

    %Remove impedance from chanlocs
    ERP.chanlocs = rmfield(ERP.chanlocs, 'impedance');
    ERP.chanlocs = rmfield(ERP.chanlocs, 'median_impedance');

    %Save
    ERP = pop_savemyerp(ERP, 'erpname', sprintf('%s_%dHzLP', sub_id, lp_thresh), ... 
                        'filename', filt_setname, ... 
                        'filepath', erp_dir, 'Warning', 'off');

end


%% Create GND

%Change directory to make saving GND easy
cd(mua_dir);

%List of filtered ERPs to include in GND
filt_sub_files = cellfun(@(x) [x(1:end-4) '_10HzLP.erp'], sub_files, 'UniformOutput', false);

%Create a GND structure
GND = erplab2GND(filt_sub_files, ...
                 'exclude_chans', {'VEOG', 'HEOG', 'blink'}, ...
                 'exp_name', 'EmoRecap2', ...
                 'out_fname', 'EmoRecap2.GND', ...
                 'bsln', [-200, -1]);

%Downsample the data in the GND from 512Hz to 128 Hz using boxcar filter
%Filter averages together each time point with the surrounding 2 time
%points
GND = decimateGND_ecf(GND, 4, 'fir', NaN, 'EmoRecap2_128Hz.GND', 0);
GND = save_matmk(GND, 'EmoRecap2_128Hz.GND', fullfile(main_dir, 'stats', 'erp'));

% Visually examine data
gui_erp(GND)
