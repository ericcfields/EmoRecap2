%Calculate F-test cluster mass permutation effect for electrode x time x
%frequency data
%
%EXAMPLE USAGE
% >> test_results = calc_Fclust_tf(data, [], [4, 5], 1e3, 0.05, chan_hood, 0.05)
%
%REQUIRED INPUTS
% data          - An electrode x time points x frequency x conditions x subjects array of
%                 data. Array will vary in number of dimensions based on how many
%                 factors there are.
% cond_subs     - Array giving the number of subjects in each condition of
%                 the between subjects factor. For example, if cond_subs is
%                 [8, 9], then there should be 17 subjects with the first 8
%                 being in condition A and the next 9 being in condition B.
%                 For fully within-subjects designs cond_subs = []
% dims          - Dimensions of the data array involved in the effect to be
%                 calculated. For example, if data is an electrode x time points
%                 x frequency x Factor A x Factor B x subjects array and you want to
%                 calculated the main effect of A, dims = 4. If you want to
%                 calculate the AxB interaciton, dims  = [4, 5].
% n_perm        - Number of permutations to use to calculate the null distribution
% alpha         - Family-wise alpha level of the test
% chan_hood     - A 2D symmetric binary matrix that indicates
%                 which channels are considered neighbors of other 
%                 channels. E.g., if chan_hood(2,10)==1, then Channel 2 
%                 and Channel 10 are nieghbors. You can produce a 
%                 chan_hood matrix using the function spatial_neighbors.m. 
% thresh_p      - The test-wise p-value threshold for cluster inclusion. If
%                 a channel/time-point has a F-value that corresponds to an
%                 uncorrected p-value greater than thresh_p, it is assigned
%                 a p-value of 1 and not considered for clustering.
%
%OUTPUT
% test_results - A struct with results of the cluster mass test
%
%
%VERSION DATE: 26 February 2026
%AUTHOR: Eric Fields
%
%NOTE: This function is provided "as is" and any express or implied warranties 
%are disclaimed. 

%Copyright (c) 2017-2019, Eric Fields
%All rights reserved.
%This code is free and open source software made available under the 3-clause BSD license.

function test_results = calc_Fclust_tf(data, cond_subs, dims, n_perm, alpha, chan_hood, thresh_p)
    
    %Re-shape data to fit ANOVA function (which expects electrode x time
    %data) by combining time points and frequencies into a single dimension
    data_sz = size(data);
    rdata = reshape(data, [data_sz(1), prod(data_sz(2:3)), data_sz(4:end)]);
    
    %%% Calculate ANOVA %%%

    if ~isempty(cond_subs) && ~isequal(cond_subs, 0) && length(cond_subs) > 1
        [F_obs, F_dist, df_effect, df_res, exact_test] = perm_spANOVA(rdata, cond_subs, dims-1, n_perm);
    else
        [F_obs, F_dist, df_effect, df_res, exact_test] = perm_rbANOVA(rdata, dims-1, n_perm);
    end

    %Re-shape results to put time points and frequencies back in their own
    %dimensions
    F_obs = reshape(F_obs, data_sz(1:3));
    F_dist = reshape(F_dist, [size(F_dist, 1) data_sz(1:3)]);
    
    %%% Calculate cluster correction %%%
    
    thresh_F = finv(1-thresh_p, df_effect, df_res); 
    [h, p, clust_info, est_alpha] = Fclust_corr_tf(F_obs, F_dist, alpha, chan_hood, thresh_F);
    
    %%% Output %%%
    
    test_results.h = h;
    test_results.p = p;
    test_results.F_obs = F_obs; 
    test_results.df = [df_effect, df_res];
    test_results.clust_info = clust_info;
    if exact_test
        test_results.estimated_alpha = est_alpha;
        test_results.exact_test = true;
    else
        test_results.estimated_alpha = NaN;
        test_results.exact_test = false;
    end
    
end
