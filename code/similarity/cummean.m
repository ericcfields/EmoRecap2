%Calculate the mean given a current mean, current n, and new data point
%
%Author: Eric Fields
%Version Date: 12 February 2025

%Copyright (c) 2025, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function [M, n] = cummean(x, M, n)
    n = n +1;
    M = (M * (n-1) + x) / n;
end
