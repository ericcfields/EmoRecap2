%Conduct one-way ANOVA with pairwise follow-ups for EmoRecap2
%
%Author: Eric Fields
%Version Date: 8 November 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function GND = EmoRecap2_cluster_oneway(GND, bins, factor_name, time_wind, chans, file_prefix)

    %Parameters
    n_perm = 1e5;
    thresh_p = 0.01;
    chan_hood = 0.085;
    
    %%%%%% MAIN EFFECT %%%%%%%

    GND = FclustGND(GND, ...
                    'bins', bins, ...  
                    'factor_names', factor_name, ...  
                    'factor_levels', length(bins), ...
                    'time_wind', time_wind, ...
                    'include_chans', chans, ...
                    'chan_hood', chan_hood, ...
                    'n_perm', n_perm, ...
                    'thresh_p', thresh_p, ...
                    'plot_raster', 'no', ...
                    'save_GND', 'no', ...
                    'output_file', fullfile('results', sprintf('%s_%s_%d-%d.xlsx', file_prefix, factor_name, time_wind(1), time_wind(2))), ...
                    'verblevel', 2);
    %Show and save raster plots for significant effects
    save_sig_rasters(GND, length(GND.F_tests), 'results', sprintf('%s_%s_%d-%d', file_prefix, factor_name, time_wind(1), time_wind(2)))


    %%%%%% PAIRWISE FOLLOW-UPS %%%%%%%

    if any(GND.F_tests(end).null_test, 'all') && length(bins) > 2

        pair_idxs = get_all_pairs(length(bins));

        for p = 1:length(pair_idxs)

            pair_idx = pair_idxs{p};
            pair = bins(pair_idx);
            bin_names = {GND.bin_info(pair).bindesc};

            GND = FclustGND(GND, ...
                            'bins', pair, ...  
                            'factor_names', factor_name, ...  
                            'factor_levels', 2, ...
                            'time_wind', time_wind, ...
                            'include_chans', chans, ...
                            'chan_hood', chan_hood, ...
                            'n_perm', n_perm, ...
                            'thresh_p', thresh_p, ...
                            'plot_raster', 'no', ...
                            'save_GND', 'no', ...
                            'output_file', fullfile('results', sprintf('EmoRecap2_%s-%s_%d-%d.xlsx', bin_names{1}, bin_names{2}, time_wind(1), time_wind(2))), ...
                            'verblevel', 2);
            %Show and save raster plots for significant effects
            save_sig_rasters(GND, length(GND.F_tests), 'results', sprintf('EmoRecap2_%s-%s_%d-%d', bin_names{1}, bin_names{2}, time_wind(1), time_wind(2)))

        end
    end

end

function pairs = get_all_pairs(n_bins)
    n_pairs = sum(2:(n_bins-1));
    pairs = cell(n_pairs, 1);
    pair_num = 0;
    for b1 = 1:n_bins
        for b2 = 1:n_bins
            if b1 < b2
                pair_num = pair_num + 1;
                pairs{pair_num} = [b1, b2];
            end
        end
    end
end
