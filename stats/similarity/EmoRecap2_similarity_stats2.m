%EmoRecap2
%Statistical analysis of similarity data
%
%Author: Eric Fields
%Version Date: 13 December 2026

eeglab;

clearvars; close all;

main_dir = EmoRecap2_main_dir();

similarity_type = 'LD2FI';
load(fullfile(main_dir, 'stats', 'similarity', 'data', sprintf('similarity_results_%s_wBetas.mat', similarity_type)));

save_output = true;


%% ANALYSIS PARAMETERS

%Cluster test parameters
n_perm = 1e4;
alpha = 0.05;
thresh_p = 0.01;

%Create "channel neighbor" matrix
if strcmp(similarity_type, 'LD2FI_freq')
    chan_hood = spatial_neighbors(sGND.chanlocs, 0.085);
else
    chan_hood = zeros(length(sGND.time_pts));
    for i = 1:length(sGND.time_pts)
        for j = 1:length(sGND.time_pts)
            if abs(i - j) <= 1
                chan_hood(i,j) = 1;
            end
        end
    end
end


%% MATCH ID VS. VALENCE MATCH

%Get data
if strcmp(similarity_type, 'LD2FI_freq')

    %Get data
    data(:, :, :, 1, :) = mean(sGND.avg_sim(:, :, :, 1:3, :), 4);
    data(:, :, :, 2, :) = mean(sGND.avg_sim(:, :, :, 4:6, :), 4);
    data(:, :, :, 3, :) = sGND.avg_sim(:, :, :, 7, :);

    %Calculate cluster test
    tic;
    test_results = calc_Fclust_tf(data, [], 4, n_perm, alpha, chan_hood, thresh_p);
    test_results(2) = calc_Fclust_tf(data(:, :, :, 1:2, :), [], 4, n_perm, alpha, chan_hood, thresh_p);
    toc;

    if save_output
        save(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_MatchTest_%s', similarity_type)), 'test_results');
    end

    return;

else

    %Get data
    data(:, :, 1, :) = mean(sGND.avg_sim(:, :, 1:3, :), 3);
    data(:, :, 2, :) = mean(sGND.avg_sim(:, :, 4:6, :), 3);
    data(:, :, 3, :) = sGND.avg_sim(:, :, 7, :);

    %Calculate cluster test
    test_results = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);
    test_results(2) = calc_Fclust(data(:, :, 1:2, :), [], 3, n_perm, alpha, chan_hood, thresh_p);

    if save_output
        save(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_MatchTest_%s', similarity_type)), 'test_results');
    end
    %load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_MatchTest_%s', similarity_type)));

    %%% PLOT %%%

    color_limits = [-0.2, 0.2];
    figure;
    h1a = EmoRecap2_plot_heatmap(sGND, 4:6, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for valence matched trials');
    if save_output
        saveas(h1a, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('ValenceMatch_%s.tif', similarity_type)));
    end

    figure;
    h1b = EmoRecap2_plot_heatmap(sGND, 1:3, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched trials');
    if save_output
        saveas(h1b, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('ItemMatch_%s.tif', similarity_type)));
    end

    color_limits = [-0.04, 0.04];
    figure;
    h1c = EmoRecap2_plot_heatmap(sGND, {1:3, 4:6}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched - valence matched');
    if save_output
        saveas(h1c, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('ItemMatch-ValenceMatch_%s.tif', similarity_type)));
    end
    if any(test_results(2).h, 'all')
        figure;
        h1d = EmoRecap2_plot_heatmap(sGND, {1:3, 4:6}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched - valence matched', test_results(2).h);
        if save_output
            saveas(h1d, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('ItemMatch-ValenceMatch_%s_sigmask.tif', similarity_type)));
        end
    end

end


%% EFFECT OF VALENCE FOR ITEM MATCH

%Plot similarity by valence
color_limits = [-0.2, 0.2];
figure;
h_pos = EmoRecap2_plot_heatmap(sGND, 1, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r item matched similarity for POS');
if save_output
    saveas(h_pos, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('POS_%s.tif', similarity_type)));
end
figure;
h_neu = EmoRecap2_plot_heatmap(sGND, 2, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r item matched similarity for NEU');
if save_output
    saveas(h_neu, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEU_%s.tif', similarity_type)));
end
figure;
h_neg = EmoRecap2_plot_heatmap(sGND, 3, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r item matched similarity for NEG');
if save_output
    saveas(h_neg, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEG_%s.tif', similarity_type)));
end

color_limits = [-0.1, 0.1];

%POS VS. NEU
test_results = calc_Fclust(sGND.avg_sim(:, :, [1, 2], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h2a = EmoRecap2_plot_heatmap(sGND, {1, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched POS - NEU');
if save_output
    saveas(h2a, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('POS-NEU_%s.tif', similarity_type)));
end
if any(test_results(1).h, 'all')
    figure;
    h2b = EmoRecap2_plot_heatmap(sGND, {1, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched POS - NEU', test_results(1).h);
    if save_output
        saveas(h2b, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('POS-NEU_%s_sigmask.tif', similarity_type)));
    end
end

%NEG VS. NEU
test_results(2) = calc_Fclust(sGND.avg_sim(:, :, [2, 3], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h3a = EmoRecap2_plot_heatmap(sGND, {3, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched NEG - NEU');
if save_output
    saveas(h3a, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEG-NEU_%s.tif', similarity_type)));
end
if any(test_results(2).h, 'all')
    figure;
    h3b = EmoRecap2_plot_heatmap(sGND, {3, 2}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched NEG - NEU', test_results(2).h);
    if save_output
        saveas(h3b, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEG-NEU_%s_sigmask.tif', similarity_type)));
    end
end

%NEG VS. POS
test_results(3) = calc_Fclust(sGND.avg_sim(:, :, [1, 3], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h4a = EmoRecap2_plot_heatmap(sGND, {3, 1}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched NEG - POS');
if save_output
    saveas(h4a, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEG-POS_%s.tif', similarity_type)));
end
if any(test_results(3).h, 'all')
    figure;
    h4b = EmoRecap2_plot_heatmap(sGND, {3, 1}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item matched NEG - POS', test_results(3).h);
    if save_output
        saveas(h4b, fullfile(main_dir, 'stats', 'similarity', 'results', 'similarity_figures', sprintf('NEG-POS_%s_sigmask.tif', similarity_type)));
    end
end

%Overall valence effect
test_results(4) = calc_Fclust(sGND.avg_sim(:, :, 1:3, :), [], 3, n_perm, alpha, chan_hood, thresh_p);

if save_output
    save(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_ValenceTest_%s', similarity_type)), 'test_results');
end
%load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_ValenceTest_%s', similarity_type)));


%%% EXPLORE SIG CLUSTERS %%%%

fprintf('\n\nNEG vs. NEU\n')
sig_clust_ids = test_results(2).clust_info.clust_ids;
sig_clust_ids(~test_results(2).h) = 0;
sig_clust_ids = array2table(sig_clust_ids);
sig_clust_ids.Properties.RowNames = string(round(sGND.time_pts, 0));
sig_clust_ids.Properties.VariableNames = string(round(sGND.time_pts, 0));
if save_output
    writetable(sig_clust_ids, fullfile(main_dir, 'stats', 'similarity', 'results', 'NEG-NEU_clusters.csv'), 'WriteRowNames',true);
end
for c_id = find(test_results(2).clust_info.null_test)
    fprintf('\nCluster %d\n', c_id);
    fprintf('p = %.3f\n', test_results(2).clust_info.pval(c_id));
    fprintf('Encoding start = %.1f\n', sGND.time_pts(min(find(sum(test_results(2).clust_info.clust_ids == c_id, 2)))));
    fprintf('Encoding end = %.1f\n', sGND.time_pts(max(find(sum(test_results(2).clust_info.clust_ids == c_id, 2)))));
    fprintf('Retrieval start = %.1f\n', sGND.time_pts(min(find(sum(test_results(2).clust_info.clust_ids == c_id, 1)))));
    fprintf('Retrieval end = %.1f\n', sGND.time_pts(max(find(sum(test_results(2).clust_info.clust_ids == c_id, 1)))));
end

fprintf('\n\nNEG vs. POS\n')
sig_clust_ids = test_results(3).clust_info.clust_ids;
sig_clust_ids(~test_results(3).h) = 0;
sig_clust_ids = array2table(sig_clust_ids);
sig_clust_ids.Properties.RowNames = string(round(sGND.time_pts, 0));
sig_clust_ids.Properties.VariableNames = string(round(sGND.time_pts, 0));
if save_output
    writetable(sig_clust_ids, fullfile(main_dir, 'stats', 'similarity', 'results', 'NEG-POS_clusters.csv'), 'WriteRowNames',true);
end
for c_id = find(test_results(3).clust_info.null_test)
    fprintf('\nCluster %d\n', c_id);
    fprintf('p = %.3f\n', test_results(3).clust_info.pval(c_id));
    fprintf('Encoding start = %.1f\n', sGND.time_pts(min(find(sum(test_results(3).clust_info.clust_ids == c_id, 2)))));
    fprintf('Encoding end = %.1f\n', sGND.time_pts(max(find(sum(test_results(3).clust_info.clust_ids == c_id, 2)))));
    fprintf('Retrieval start = %.1f\n', sGND.time_pts(min(find(sum(test_results(3).clust_info.clust_ids == c_id, 1)))));
    fprintf('Retrieval end = %.1f\n', sGND.time_pts(max(find(sum(test_results(3).clust_info.clust_ids == c_id, 1)))));
end


%% EFFECT OF VALENCE FOR CATEGORY MATCH

%POS VS. NEU
test_results(1) = calc_Fclust(sGND.avg_sim(:, :, [4, 5], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h5a = EmoRecap2_plot_heatmap(sGND, {4, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for category matched POS - NEU');
if any(test_results(1).h, 'all')
    figure;
    h5b = EmoRecap2_plot_heatmap(sGND, {4, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for  category matched POS - NEU', test_results(1).h);
end

%NEG VS. NEU
test_results(2) = calc_Fclust(sGND.avg_sim(:, :, [6, 5], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h6a = EmoRecap2_plot_heatmap(sGND, {6, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for category matched NEG - NEU');
if any(test_results(2).h, 'all')
    figure;
    h6b = EmoRecap2_plot_heatmap(sGND, {6, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for  category matched NEG - NEU', test_results(2).h);
end

%NEG VS. POS
test_results(3) = calc_Fclust(sGND.avg_sim(:, :, [6, 4], :), [], 3, n_perm, alpha, chan_hood, thresh_p);
figure;
h7a = EmoRecap2_plot_heatmap(sGND, {6, 4}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for category matched NEG - POS');
if any(test_results(3).h, 'all')
    figure;
    h7b = EmoRecap2_plot_heatmap(sGND, {6, 4}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for  category matched NEG - POS', test_results(3).h);
end

%Overall valence effect
test_results(4) = calc_Fclust(sGND.avg_sim(:, :, 4:6, :), [], 3, n_perm, alpha, chan_hood, thresh_p);


%% VALENCE X MATCH TYPE (ID VS. VALENCE)

%Get data formatted for testing interaction
n_time_pts = length(sGND.time_pts);
n_subs = length(sGND.indiv_subnames);
int_data = reshape(sGND.avg_sim(:, :, 1:6, :), [n_time_pts, n_time_pts, [3, 2], n_subs]);

%Test valence x match type interaction
test_results = calc_Fclust(int_data, [], [3, 4], n_perm, alpha, chan_hood, thresh_p);

color_limits = [-0.08, 0.08];

%POS
figure;
h8a = EmoRecap2_plot_heatmap(sGND, {1, 4}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched POS');
if any(test_results.h, 'all')
    figure;
    h8b = EmoRecap2_plot_heatmap(sGND, {1, 4}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched POS', test_results.h);
end

%NEU
figure;
h9a = EmoRecap2_plot_heatmap(sGND, {2, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched NEU');
if any(test_results.h, 'all')
    figure;
    h9b = EmoRecap2_plot_heatmap(sGND, {2, 5}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched NEU', test_results.h);
end

%NEU
figure;
h10a = EmoRecap2_plot_heatmap(sGND, {3, 6}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched NEG');
if any(test_results.h, 'all')
    figure;
    h10b = EmoRecap2_plot_heatmap(sGND, {3, 6}, color_limits, 1:length(sGND.indiv_subnames), 'Pearson r similarity for item vs. category matched NEG', test_results.h);
end


if save_output
    save(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_ValenceXMatch_%s', similarity_type)), 'test_results');
end


%% VIVIDNESS

%Test all trials against zero
data = zeros(size(sGND.slopes, 1), size(sGND.slopes, 2), 2, size(sGND.slopes, 4));
data(:, :, 2, :) = sGND.slopes(:, :, 4, :);
assert(~any(isnan(data), 'all'));
test_results = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Test all trials against zero for only hits
data = zeros(size(sGND.slopes, 1), size(sGND.slopes, 2), 2, size(sGND.slopes, 4));
data(:, :, 2, :) = sGND.slopes(:, :, 8, :);
assert(~any(isnan(data), 'all'));
test_results(2) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Test hits vs. misses for all trials
data = zeros(size(sGND.slopes, 1), size(sGND.slopes, 2), 2, size(sGND.slopes, 4));
data(:, :, 2, :) = sGND.slopes(:, :, 12, :);
assert(~any(isnan(data), 'all'));
test_results(3) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Test for valence differences
data = sGND.slopes(:, :, 1:3, :);
assert(~any(isnan(data), 'all'));
test_results(4) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Test for valence differences only for hits
data = sGND.slopes(:, :, 5:7, :);
data = data(:, :, :, ~any(isnan(data), 1:3));
assert(~any(isnan(data), 'all'));
test_results(5) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Test for valence differences in hits vs. misses
data = sGND.slopes(:, :, 9:11, :);
data = data(:, :, :, ~squeeze(any(isnan(data), 1:3)));
assert(~any(isnan(data), 'all'));
test_results(6) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%%%%% PAIRWISE %%%%%

%POS vs. NEU (all trials)
data = sGND.slopes(:, :, [1, 2], :);
assert(~any(isnan(data), 'all'));
test_results(7) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%NEG vs. NEU (all trials)
data = sGND.slopes(:, :, [3, 2], :);
assert(~any(isnan(data), 'all'));
test_results(8) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%NEG vs. POS (all trials)
data = sGND.slopes(:, :, [3, 1], :);
assert(~any(isnan(data), 'all'));
test_results(9) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%%%%% CONTROLLING FOR VALENCE %%%%%

%Beta averaged across valence against zero for all trials
data = zeros(size(sGND.slopes, 1), size(sGND.slopes, 2), 2, size(sGND.slopes, 4));
data(:, :, 2, :) = mean(sGND.slopes(:, :, 1:3, :), 3);
assert(~any(isnan(data), 'all'));
test_results(10) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

%Beta averaged across valence against zero for remembered vs. forgotten (binary)
data = zeros(size(sGND.slopes, 1), size(sGND.slopes, 2), 2, size(sGND.slopes, 4));
data(:, :, 2, :) = mean(sGND.slopes(:, :, 9:11, :), 3);
data = data(:, :, :, ~squeeze(any(isnan(data), 1:3)));
assert(~any(isnan(data), 'all'));
test_results(11) = calc_Fclust(data, [], 3, n_perm, alpha, chan_hood, thresh_p);

if save_output
    save(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_VividnessERS_%s', similarity_type)), 'test_results');
end
%load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_VividnessERS_%s', similarity_type)), 'test_results');


%%%%%%%%%% SUMMARIZE CLUSTERS %%%%%%%%%%

test_id = 7;
for c_id = find(test_results(test_id).clust_info.null_test)
    fprintf('\nCluster %d\n', c_id);
    fprintf('p = %.3f\n', test_results(test_id).clust_info.pval(c_id));
    fprintf('Encoding start = %.1f\n', sGND.time_pts(min(find(sum(test_results(test_id).clust_info.clust_ids == c_id, 2)))));
    fprintf('Encoding end = %.1f\n', sGND.time_pts(max(find(sum(test_results(test_id).clust_info.clust_ids == c_id, 2)))));
    fprintf('Retrieval start = %.1f\n', sGND.time_pts(min(find(sum(test_results(test_id).clust_info.clust_ids == c_id, 1)))));
    fprintf('Retrieval end = %.1f\n', sGND.time_pts(max(find(sum(test_results(test_id).clust_info.clust_ids == c_id, 1)))));
end


%% %%% PLOT %%%%%

close all;

color_limits = [-0.10, 0.10];

bin = 4;
test_num = 1;

intercept = 0;
vividness = 1;


plot_data = mean(sGND.intercepts(:, :, bin, :), 4)*intercept + mean(sGND.slopes(:, :, bin, :), 4)*vividness;
%plot_data = mean(sGND.slopes(:, :, 3, :), 4) - mean(sGND.slopes(:, :, 2, :), 4);
mask = test_results(test_num).p > .05;
%mask = test_results(test_num).F_obs < finv(.95, 1, 33);


%Plot vividness to ERS betas
figure;
h_vivid1 = heatmap(sGND.time_pts, sGND.time_pts, plot_data, 'ColorMap', turbo, 'ColorLimits', color_limits, 'MissingDataColor', [0.9, 0.9, 0.9]);
h_vivid1.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h_vivid1.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h_vivid1.XLabel = 'Retrieval';
h_vivid1.YLabel = 'Encoding';
h_vivid1.GridVisible = 'off';

%Plot significance masked vividness to ERS betas
plot_data_sig = plot_data;
plot_data_sig(mask) = NaN;
figure;
h_vivid2 = heatmap(sGND.time_pts, sGND.time_pts, plot_data_sig, 'ColorMap', turbo, 'ColorLimits', color_limits, 'MissingDataColor', [0.9, 0.9, 0.9]);
h_vivid2.XDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h_vivid2.YDisplayLabels(~mod(sGND.time_pts, 10) == 0) = {''};
h_vivid2.XLabel = 'Retrieval';
h_vivid2.YLabel = 'Encoding';
h_vivid2.GridVisible = 'off';


%% EXPLORE OVERLAP IN VARIOUS RESULTS

%Load relevant results
tr_match = load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_MatchTest_%s', similarity_type)), 'test_results');
tr_match = tr_match.test_results;
tr_valence = load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_ValenceTest_%s', similarity_type)), 'test_results');
tr_valence = tr_valence.test_results;
tr_vivid = load(fullfile(main_dir, 'stats', 'similarity', 'results', sprintf('EmoRecap2_MassUniResults_VividnessERS_%s', similarity_type)), 'test_results');
tr_vivid = tr_vivid.test_results;

%Examine overlap between the vividness effect and other key effects
fprintf('Pct NEG-NEU ERS effect in vividness effect = %.f%%\n', (sum(tr_valence(2).h & tr_vivid(3).h, 'all') / sum(tr_valence(2).h, 'all'))*100);
fprintf('Pct vividness effect in NEG-NEU ERS effect = %.f%%\n', (sum(tr_valence(2).h & tr_vivid(3).h, 'all') / sum(tr_vivid(3).h, 'all'))*100);
fprintf('Pct NEG-POS ERS effect in vividness effect = %.f%%\n', (sum(tr_valence(3).h & tr_vivid(3).h, 'all') / sum(tr_valence(3).h, 'all'))*100);
fprintf('Pct vividness effect in NEG-POS ERS effect = %.f%%\n', (sum(tr_valence(3).h & tr_vivid(3).h, 'all') / sum(tr_vivid(3).h, 'all'))*100);
fprintf('Pct Item vs. Valence match ERS effect in vividness effect = %.f%%\n', (sum(tr_match(2).h & tr_vivid(3).h, 'all') / sum(tr_match(2).h, 'all'))*100);
fprintf('Pct vividness effect in Item vs. Valence match ERS effect = %.f%%\n', (sum(tr_match(2).h & tr_vivid(3).h, 'all') / sum(tr_vivid(3).h, 'all'))*100);

%Find encoding time points that show NEG-NEU valence effect
n_retrieval_points = sum(tr_valence(2).F_obs, 2); 
figure; 
plot(sGND.time_pts, n_retrieval_points);

%Find encoding time points that show NEG-POS valence effect
n_retrieval_points = sum(tr_valence(3).F_obs, 2); 
figure; 
plot(sGND.time_pts, n_retrieval_points);

%Find encoding time points that show match effect
n_retrieval_points = sum(tr_match(2).F_obs, 2); 
figure; 
plot(sGND.time_pts, n_retrieval_points);

%Find encoding time points that show vividness effect
n_retrieval_points = sum(tr_vivid(3).F_obs, 2); 
figure; 
plot(sGND.time_pts, n_retrieval_points);
