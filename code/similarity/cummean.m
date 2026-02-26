%Calculate the mean given a current mean, current N, and new data point
%
%Author: Eric Fields
%Version Date: 26 February 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function [M, N] = cummean(x, M, N)
    N = N + 1;
    M = (M * (N-1) + x) / N;
end
