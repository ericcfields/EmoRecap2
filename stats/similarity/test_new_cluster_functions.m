%% Just making sure reshape works as expected

data = sGND.avg_sim;

rdata = reshape(data, [30, 295*295, 7 , 33]);

for i = 1:295
    for j = 1:295
        idx = (j-1)*295 + i;
        assert(isequal(squeeze(data(:, i, j, :, :)), squeeze(rdata(:, idx, :, :))));
    end
end

rrdata = reshape(rdata, size(data));
assert(isequal(data, rrdata));

%% SET-UP

eeglab;

clearvars; close all;

main_dir = EmoRecap2_main_dir();

load(fullfile(main_dir, 'stats', 'similarity', 'similarity_results_LD2FI_freq.mat'));


%% TEST FUNCTIONS

%Cluster test parameters
n_perm = 100;
alpha = 0.05;
thresh_p = 0.01;
cond_subs = [];
dims = 4;

%Create channel neighbor matrix
chan_hood = spatial_neighbors(sGND.chanlocs, 0.08);

data = sGND.avg_sim(:, :, :, 1:2, :);
data(:, 103, 170, 2, :) = data(:, 103, 170, 2, :) + 1000;

test_results = calc_Fclust_tf(data, cond_subs, dims, n_perm, alpha, chan_hood, thresh_p);
