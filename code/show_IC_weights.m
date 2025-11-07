function ic_weights_table = show_IC_weights(EEG, IC, show_table)
    if nargin < 3
        show_table = true;
    end
    ic_weights_table = table;
    ic_weights_table(:, 'channel') = {EEG.chanlocs.labels}';
    ic_weights_table(:, 'weight') = num2cell(EEG.icaweights(IC, :)');
    ic_weights_table(:, 'Z_weight') = num2cell(zscore(EEG.icaweights(IC, :))');
    if show_table
        disp(ic_weights_table);
    end
end