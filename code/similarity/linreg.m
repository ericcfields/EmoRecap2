%Convenience function to conduct simple regression with intercept added and
%returning NaN (rather than 0) when the predictor matrix is rank deficient
%
%Author: Eric Fields
%Version Date: 8 October 2026
%
%INPUTS
% x   - predictor variable; if this is an empty array, a intercept only
%       regression is run
% y   - outcome variable
% idx - subset of rows in x and y to use in regression
%
%OUTPUTS
% b - regression coefficients

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function b = linreg(y, x, idx)
    
    %Remove rows with missing data in x or y
    nan_idx = isnan(y) | any(isnan(x), 2);
    if nargin < 3
        idx = ~nan_idx;
    else
        idx = idx & ~nan_idx;
    end

    %Add intercept as first regressor
    x = [ones(length(y), 1) x];

    %Run regression; return NaN if X is rank deficient
    if rank(x(idx, :)) < size(x(idx, :), 2)
        b = NaN(size(x, 2), 1);
    else
        b = regress(y(idx), x(idx, :));
    end

end
