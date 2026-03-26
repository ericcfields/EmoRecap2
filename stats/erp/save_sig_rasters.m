%For a given test in the GND, show and save raster plots only for effects
%with significant time points
%
%INPUTS
% GND         - GND variable with tests
% t           - test number in the GND
% save_dir    - directory to save raster figures
% file_prefix - prefix for raster figure files
% filetype    - image type
%
%Author:Eric Fields
%Version Date: 26 March 2026

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function save_sig_rasters(GND, t, save_dir, file_prefix, filetype)
    
    %Assign default values to missing variables
    if nargin < 4
        file_prefix = GND.exp_desc;
    end
    if nargin < 5
        filetype = '.tif';
    end

    if ~isempty(file_prefix) && ~strcmp(file_prefix(end), '_')
        file_prefix = [file_prefix '_'];
    end

    if isscalar(GND.F_tests(t).factors)

        if any(any(GND.F_tests(t).null_test))
            F_sig_raster(GND, t, 'use_color', 'rgb', 'x_ticks', 0:200:1000);
            saveas(gcf, fullfile(save_dir, sprintf('%s%s.%s', file_prefix, GND.F_tests(t).factors{1}, filetype)));
        end
    
    else
    
        for f = 1:length(GND.F_tests(t).factors)
            if any(any(GND.F_tests(t).null_test.(GND.F_tests(t).factors{f})))
                F_sig_raster(GND, length(GND.F_tests), 'effect', GND.F_tests(t).factors{f}, 'use_color', 'rgb', 'x_ticks', 0:200:1000);
                saveas(gcf, fullfile(save_dir, sprintf('%s%s.%s', file_prefix, GND.F_tests(t).factors{f}, filetype)));
            end
        end
    
    end

end
