%Convenience function to conduct simple regression with intercept added and
%returning NaN (rather than 0) when the predictor matrix is rank deficient
%
%Author: Eric Fields
%Version Date: 30 September 2026
%
%INPUTS
% x - predictor variable; if this is an empty array, a intercept only
%     regression is run
% y - outcome variable
% idx = subset of rows in x and y to use in regression
%
%OUTPUTS
% b - regression coefficient for the predictor varible; if an intercept
%     only regression, the intercept is returned

%Copyright (c) 2026, Eric Fields
%This code is free and open source software made available under the terms 
%of the 3-clause BSD license:
%https://opensource.org/licenses/BSD-3-Clause

function b = linreg(y, x, idx)
    
    %Remove rows with missing data in y
    if nargin < 3
        idx = ~isnan(y);
    else
        idx = idx & ~isnan(y);
    end
    
    %Check that we are dealig with simple regression and x and y match in
    %size
    if ~isempty(x)
        assert(size(x, 2) == 1);
        assert(size(x, 1) == size(y, 1));
    end
    assert(size(y, 2) == 1);

    %Add intercept column
    x = [ones(length(y), 1) x];

    %Run regression; return NaN if X is rank deficient
    if rank(x(idx, :)) < size(x(idx, :), 2)
        b = NaN;
    else
        coeffs = regress(y(idx), x(idx, :));
        if size(x, 2) == 2
            b = coeffs(2);
        else
            b = coeffs;
        end
    end

end
