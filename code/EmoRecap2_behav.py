# -*- coding: utf-8 -*-
"""
Process behvavioral data for EmoRecap2

Author: Eric Fields
Version Date: 7 October 2025

Copyright (c) 2025, Eric Fields
This code is free and open source software made available under the terms of the 3-clause BSD license:
https://opensource.org/licenses/BSD-3-Clause
"""

import os
from os.path import join

import numpy as np
import scipy.stats as sps
import pandas as pd

pd.set_option('future.no_silent_downcasting', True)


def SDT(hits, misses, fas, crs, warn0=True):
    """ 
    Calculate several signal detection measures from number of hits, misses,
    false alarms, and correct rejections
    
    adapted from:
    Jonas Kristoffer Lindeløv
    https://lindeloev.net/calculating-d-in-python-and-php/
    
    Reference for formulas:
    Stanislaw, H., & Todorov, N. (1999). Calculation of signal detection theory 
    measures. Behavior Research Methods, Instruments, & Computers, 31(1), 137-149.
    
    Calculations checked against: 
    https://www.computerpsych.com/Research_Software/sps.normDist/Online/Detection_Theory
    """
    
    # Floors and ceilings are replaced by half hits and half FA's
    half_hit = 0.5 / (hits + misses)
    half_fa = 0.5 / (fas + crs)
 
    # Calculate hit_rate and avoid d' = Inf
    hit_rate = hits / (hits + misses)
    if hit_rate == 1:
        if warn0:
            print('WARNING: Hit rate = 1 and was replaced with 1 - 0.5/n')
        hit_rate = 1 - half_hit
    if hit_rate == 0:
        if warn0:
            print('WARNING: Hit rate = 0 and was replaced with 0.5/n')
        hit_rate = half_hit
 
    # Calculate false alarm rate and avoid d' = Inf
    fa_rate = fas / (fas + crs)
    if fa_rate == 1:
        #print('WARNING: FA rate = 1 and was replaced with 1 - 0.5/n')
        fa_rate = 1 - half_fa
    if fa_rate == 0:
        #print('WARNING: FA rate = 0 and was replaced with 0.5/n')
        fa_rate = half_fa
        
    #Calculate parametric measures: d', beta, c and Az
    out = {}
    Z_HR = sps.norm.ppf(hit_rate)
    Z_FA = sps.norm.ppf(fa_rate)
    out['dprime'] = Z_HR - Z_FA #d'
    out['Az']     = sps.norm.cdf(out['dprime'] / np.sqrt(2)) #AUC estimated from d'
    out['beta']   = np.exp((Z_FA**2 - Z_HR**2) / 2) #β
    out['c']      = -(Z_HR + Z_FA) / 2 #criterion
    
    #Calculate non-parametric measures
    out['A'] = (0.5 + np.sign(hit_rate - fa_rate) *
                ( ((hit_rate - fa_rate)**2 + np.abs(hit_rate - fa_rate)) /
                  (4 * max((hit_rate, fa_rate)) - 4 * hit_rate * fa_rate))) #A' (non-parametric AUC)

    out['B'] = (np.sign(hit_rate - fa_rate) *
                ( (hit_rate*(1-hit_rate) - fa_rate*(1-fa_rate)) /
                  (hit_rate*(1-hit_rate) + fa_rate*(1-fa_rate)))) #B'' (non-parametric bias)
    
    return out


def get_sub_st_data(sub_id):
    """
    Get trial level data for a single subject
    """
    
    #Find psychopy file
    behav_file = [file for file in os.listdir(join(main_dir, 'psychopy')) if file.startswith(sub_id) and file.endswith('.csv')]
    assert len(behav_file) == 1
    behav_file = join(main_dir, 'psychopy', behav_file[0])
    
    #Import psychopy data
    behav_data = pd.read_csv(behav_file)
    #Replace periods
    behav_data.columns = [x.replace('.', '_') for x in behav_data.columns]
    
    #Check if list matches subject ID
    assert len(behav_data.loc[behav_data['list'].notna(), 'list'].unique()) == 1
    list_num = behav_data.loc[behav_data['list'].notna(), 'list'].unique()[0]
    if  list_num != int(sub_id[:2]):
        print('%s was run on list %d' % (sub_id, list_num))
    
    #Get relevant data from retrieval trials
    if behav_data['vividness_rating_response'].notna().sum() != 288:
        print('WARNING: # retrieval trials not 288 for %s' % sub_id)
    st_data = behav_data.loc[behav_data['vividness_rating_response'].notna(),
                             ['valence', 'mem_cond', 'list', 'unique_id', 
                              'pair', 'block', 'full_image', 'LD_image', 'valence_rating_response', 
                              'valence_rating_rt', 'vividness_rating_response', 'vividness_rating_rt', 
                              'luminance_LD', 'luminance_full', 'edge_density_LD', 
                              'edge_density_full', 'feature_congestion_LD', 'feature_congestion_full', 
                              'subband_entropy_LD', 'subband_entropy_full', 'Valence_Avg', 
                              'Arousal_Avg', 'Relevance_Avg', 'Recreate_Avg', 'content']]
    #Rename some columns for clarity
    st_data.rename({'Valence_Avg': 'valence_rating',
                    'Arousal_Avg': 'arousal_rating',
                    'Relevance_Avg': 'relevance_rating',
                    'Recreate_Avg': 'recreate_rating'},
                   axis=1, inplace=True)
    
    #Add some columns
    st_data.insert(0, 'sub_id', sub_id)
    st_data.insert(1, 'item', st_data['valence'] + st_data['unique_id'].apply(lambda x: '%02d' % x))
    st_data.insert(st_data.columns.get_loc('vividness_rating_response')+1, 'old_new', np.nan)
    st_data.loc[st_data['vividness_rating_response'].isin([1.0, 2.0, 3.0]), 'old_new'] = 1
    st_data.loc[st_data['vividness_rating_response'] == 0.0, 'old_new'] = 0
    st_data.insert(st_data.columns.get_loc('block'), 'ret_order', range(1, len(st_data)+1))
    st_data.insert(st_data.columns.get_loc('ret_order'), 'enc_order', np.nan)
    
    #Add encoding data
    if sub_id != '12_EmoRecap2':
        assert behav_data['valence_rating_response'].notna().sum() == 192
    if behav_data['valence_rating_response'].notna().sum() != 192:
        print('WARNING: # retrieval trials not 192 for %s' % sub_id)
    enc_data = behav_data[behav_data['valence_rating_response'].notna()]
    enc_order = 0
    for row in enc_data.index:
        st_idx = st_data['full_image'] == enc_data.loc[row, 'full_image']
        assert st_idx.sum() == 1
        enc_order += 1
        st_data.loc[st_idx, 'enc_order'] = enc_order
        st_data.loc[st_idx, 'valence_rating_response'] = enc_data.loc[row, 'valence_rating_response']
        st_data.loc[st_idx, 'valence_rating_rt'] = enc_data.loc[row, 'valence_rating_rt']
    assert st_data.loc[st_data['mem_cond']=='old', 'enc_order'].notna().all()
    assert st_data.loc[st_data['mem_cond']=='new', 'enc_order'].isna().all()
    
    #Sort and re-index
    st_data.sort_values(['block', 'enc_order', 'ret_order'], inplace=True)
    st_data.reset_index(drop=True, inplace=True)
    
    return st_data


#%% SET-UP

main_dir = r'C:\Users\E_FIELDS2\Documents\ECF\Research\EmoRecap2\DATA'

sub_ids = [file[:12] for file in os.listdir(join(main_dir, 'psychopy')) if file[:1].isdigit() and file.endswith('.csv')]


#%% GET SINGLE TRIAL DATA FOR ALL SUBJECTS

all_st = pd.DataFrame()

for sub_id in sub_ids:
    
    #Get data for this subject
    st_data = get_sub_st_data(sub_id)
    
    #Fix problems
    if sub_id == 'VM_EmoRecap2':
        #Convert 5 point valence scale to 7 point
        st_data['valence_rating_response'] = st_data['valence_rating_response'] * (3/2)
        #Convert vividness from 1-4 to 0-4
        st_data['vividness_rating_response'] += -1
        #Recalculate old-new
        st_data.loc[st_data['vividness_rating_response'].isin([1.0, 2.0, 3.0]), 'old_new'] = 1
        st_data.loc[st_data['vividness_rating_response'] == 0.0, 'old_new'] = 0
    elif sub_id == '22_EmoRecap2':
        #Remove trials that were repeated due to computer error
        rp_unique_ids = np.array([40, 69, 30, 66, 67, 29, 92, 37, 69, 74, 20, 39, 59, 59, 21])
        assert all(st_data.loc[0:14, 'unique_id'] == rp_unique_ids)
        st_data = st_data[15:]

    #Concatenate with previous subjects
    all_st = pd.concat((all_st, st_data))

#Update index
all_st.reset_index(drop=True, inplace=True)

#Output single trial data
all_st.to_csv(join(main_dir, 'stats', 'behavioral', 'EmoRecap2_behav_single_trial.csv'), index=False)


#%% CREATE SUBJECT AVERAGED DATA

mux = pd.MultiIndex.from_arrays([np.sort(sub_ids*3), ['NEU', 'POS', 'NEG']*len(sub_ids)], names=['sub_id', 'valence'])
sub_data = pd.DataFrame(index=mux)

for sub_id in sub_ids:
    
    for val in ['NEU', 'POS', 'NEG']:
        
        idx = (sub_id, val)
        
        subset_idx = ((all_st['sub_id'] == sub_id) & (all_st['valence'] == val))
        if sub_id != '12_EmoRecap2' and sub_id != '22_EmoRecap2':
            assert subset_idx.sum() == 96
        if subset_idx.sum() != 96:
            print('WARNING: Wrong trial numbers for %s' % sub_id)
        subset = all_st[subset_idx]
        
        #Encoding valence ratings
        sub_data.loc[idx, 'valence_resp'] = subset['valence_rating_response'].mean()
        
        #Valence accuracy
        if val == 'NEU':
            sub_data.loc[idx, 'val_accuracy'] = subset.loc[subset['valence_rating_response'].notna(),'valence_rating_response'].isin([-1, 0, 1]).mean()
        elif val == 'POS':
            sub_data.loc[idx, 'val_accuracy'] = subset.loc[subset['valence_rating_response'].notna(),'valence_rating_response'].isin([1, 2,3]).mean()
        elif val == 'NEG':
            sub_data.loc[idx, 'val_accuracy'] = subset.loc[subset['valence_rating_response'].notna(),'valence_rating_response'].isin([-3, -2, -1]).mean()
            
        #Valence variance explained
        val_arr = all_st.loc[(all_st['sub_id'] == sub_id) & all_st['valence_rating_response'].notna(), 'valence'].replace({'NEG': -1, 'NEU': 0, 'POS': 1}).infer_objects(copy=False).values
        rating_arr = all_st.loc[(all_st['sub_id'] == sub_id) & all_st['valence_rating_response'].notna(), 'valence_rating_response'].values
        sub_data.loc[idx, 'val_r'] = sps.pearsonr(val_arr, rating_arr).statistic
        
        #Retrieval vividnes ratings
        sub_data.loc[idx, 'new_vivid_rating'] = subset.loc[subset['mem_cond'] == 'new', 'vividness_rating_response'].mean()
        sub_data.loc[idx,'old_vivid_rating'] = subset.loc[subset['mem_cond'] == 'old', 'vividness_rating_response'].mean()
        sub_data.loc[idx, 'hit_vivid_rating'] = subset.loc[(subset['mem_cond'] == 'old') & (subset['old_new'] == 1), 'vividness_rating_response'].mean()
        
        #Calculate hits, misses, false alarms, and correct rejections
        hits = sum((subset['mem_cond'] == 'old') & (subset['old_new'] == 1))
        misses = sum((subset['mem_cond'] == 'old') & (subset['old_new'] == 0))
        if (hits + misses) != 64:
            print('WARNING: Wrong trial numbers for %s' % sub_id)
        FA = sum((subset['mem_cond'] == 'new') & (subset['old_new'] == 1))
        CR = sum((subset['mem_cond'] == 'new') & (subset['old_new'] == 0))
        if (FA + CR) != 32:
            print('WARNING: Wrong trial numbers for %s' % sub_id)
        
        #Calculate hit and false alarm rate
        sub_data.loc[idx, 'hit_rate'] = hits / (hits + misses)
        sub_data.loc[idx, 'FA_rate'] = FA / (FA + CR)
        
        #Calculate signal detection measures
        sd_results = SDT(hits, misses, FA, CR, warn0=False)
        sub_data.loc[idx, 'dprime'] = sd_results['dprime']
        sub_data.loc[idx, 'Az'] = sd_results['Az']
        sub_data.loc[idx, 'beta'] = sd_results['beta']
        sub_data.loc[idx, 'c'] = sd_results['c']
        sub_data.loc[idx, 'A'] = sd_results['A']
        sub_data.loc[idx, 'B'] = sd_results['B']
        
#Output long format data
sub_data.to_csv(join(main_dir, 'stats', 'behavioral', 'EmoRecap2_behav_subavg_long.csv'))

#Convert to wide format
sub_data_wide = sub_data.reset_index()
sub_data_wide = sub_data_wide.pivot(index='sub_id', columns='valence')
#Collapse column multi-index
sub_data_wide.columns = ['_'.join(col) for col in sub_data_wide.columns]

#Output wide format data
sub_data_wide.to_csv(join(main_dir, 'stats', 'behavioral', 'EmoRecap2_behav_subavg_wide.csv'))
