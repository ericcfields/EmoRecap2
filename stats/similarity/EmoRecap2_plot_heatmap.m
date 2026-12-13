%Convenience function to plot a heatmap of similarity values
%
%Author: Eric Fields
%Version Date: 11 December 2026
%
%INPUTS
% sGND - sGND variable with similarity data
% bins - bins to plot; if more than one, the average of the bins will be
%        plotted; if a cell array of size two, the difference between the
%        sets of bins will be plotted
% color_limits - ends of the color scale
% sub_nums - which subject(s) to plot; if more than one, the average across
%            subjects is plotted {default: all subjects}
% title - title of plot {default: ''}
% sig_mask - logical array indicating which time points are significant; to
%            not mask for significance, use false {default: false}
% color_map - built-in MATLAB colormap to use {default: turbo}

function hm = EmoRecap2_plot_heatmap(sGND, bins, color_limits, sub_nums, title, sig_mask, color_map)
    
    %Set input defaults
    if nargin < 7
        color_map = turbo;
    end
    if nargin < 6
        sig_mask = false;
    end
    if nargin < 5
        title = '';
    end
    if (nargin < 4) || isempty(sub_nums) || all(isnan(sub_nums))
        sub_nums = 1:length(sGND.indiv_subnames);
    end

    %Time points for x- and y-axis
    time_pts = round(sGND.time_pts);

    %Get similarity data to plot
    if iscell(bins)
        if length(bins) ~= 2
            error('For difference plots, the bins input must be a cell array with a length of 2');
        end
        plot_data = mean(sGND.avg_sim(:, :, bins{1}, sub_nums) - sGND.avg_sim(:, :, bins{2}, sub_nums), [3, 4]);
    else
        plot_data = mean(sGND.avg_sim(:, :, bins, sub_nums), [3, 4]);
    end

    %Mask for significance
    if any(sig_mask, 'all')
        plot_data(~sig_mask) = NaN;
    end

    hm = heatmap(time_pts, time_pts, plot_data, 'Colormap', color_map, 'ColorLimits', color_limits, 'MissingDataColor',[0.9, 0.9, 0.9]);
    hm.FontSize = 14;
    hm.Title = title;
    hm.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
    hm.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
    hm.XLabel = 'Retrieval';
    hm.YLabel = 'Encoding';
    hm.GridVisible = 'off';

end