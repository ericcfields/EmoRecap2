# -*- coding: utf-8 -*-
"""
Process behvavioral data for EmoRecap2

Author: Eric Fields
Version Date: 8 October 2024

Copyright (c) 2024, Eric Fields
All rights reserved.
This code is free and open source software made available under the terms of the 3-clause BSD license:
https://opensource.org/licenses/BSD-3-Clause
"""

import os
from os.path import join

import numpy as np
import scipy.stats as sps
import pandas as pd


def SDT(hits, misses, fas, crs):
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
        print('WARNING: Hit rate = 1 and was replaced with 1 - 0.5/n')
        hit_rate = 1 - half_hit
    if hit_rate == 0:
        print('WARNING: Hit rate = 0 and was replaced with 0.5/n')
        hit_rate = half_hit
 
    # Calculate false alarm rate and avoid d' = Inf
    fa_rate = fas / (fas + crs)
    if fa_rate == 1:
        print('WARNING: FA rate = 1 and was replaced with 1 - 0.5/n')
        fa_rate = 1 - half_fa
    if fa_rate == 0:
        print('WARNING: FA rate = 0 and was replaced with 0.5/n')
        fa_rate = half_fa
        
    #Calculate parametric measures: d', beta, c and Az
    out = {}
    out['dprime'] = sps.norm.ppf(hit_rate) - sps.norm.ppf(fa_rate) #d'
    out['Az']     = sps.norm.cdf(out['dprime'] / np.sqrt(2)) #AUC estimated from d'
    out['beta']   = np.exp((sps.norm.ppf(fa_rate)**2 - sps.norm.ppf(hit_rate)**2) / 2) #β
    out['c']      = -(sps.norm.ppf(hit_rate) + sps.norm.ppf(fa_rate)) / 2 #criterion
    
    #Calculate non-parametric measures
    out['A'] = (0.5 + np.sign(hit_rate - fa_rate) *
                ( ((hit_rate - fa_rate)**2 + np.abs(hit_rate - fa_rate)) /
                  (4 * max((hit_rate, fa_rate)) - 4 * hit_rate * fa_rate))) #A' (non-parametric AUC)

    out['B'] = (np.sign(hit_rate - fa_rate) *
                ( (hit_rate*(1-hit_rate) - fa_rate*(1-fa_rate)) /
                  (hit_rate*(1-hit_rate) + fa_rate*(1-fa_rate)))) #B'' (non-parametric bias)
    
    return out


#%% SET-UP

main_dir = r'C:\Users\fieldsec\OneDrive - Westminster College\Documents\ECF\Research\EmoRecap2\DATA'

sub_id = input('Sub ID: ')

#Find psychopy file
behav_file = [file for file in os.listdir(join(main_dir, 'psychopy')) if file.startswith(sub_id) and file.endswith('.csv')]
assert len(behav_file) == 1
behav_file = join(main_dir, 'psychopy', behav_file[0])

#Import psychopy data
behav_data = pd.read_csv(behav_file)
#Replace periods
behav_data.columns = [x.replace('.', '_') for x in behav_data.columns]


#%% FIX PROBLEMS

if sub_id == 'VM_EmoRecap2':
    
    #Convert 5 point valence scale to 7 point
    behav_data['valence_rating_response'] = behav_data['valence_rating_response'] * (3/2)
    
    #Convert vividness from 1-4 to 0-4
    behav_data['vividness_rating_response'] += -1


#%% CALCULATE MEMORY STATS

#Create binary old/new response from rating
behav_data.loc[behav_data['vividness_rating_response'].isin([1.0, 2.0, 3.0]), 'old_new'] = 'old'
behav_data.loc[behav_data['vividness_rating_response'] == 0.0, 'old_new'] = 'new'

mem_data = pd.DataFrame()

for val in ['NEU', 'POS', 'NEG']:
    
    #Get retrieval trials in valence condition
    subset_idx = ((behav_data['valence'] == val) &
                  (behav_data['vividness_rating_response'].notna()))
    assert subset_idx.sum() == 96
    subset = behav_data[subset_idx]
    
    #Calculate hits, misses, false alarms, and correct rejections
    hits = sum((subset['mem_cond'] == 'old') & (subset['old_new'] == 'old'))
    misses = sum((subset['mem_cond'] == 'old') & (subset['old_new'] == 'new'))
    assert (hits + misses) == 64
    FA = sum((subset['mem_cond'] == 'new') & (subset['old_new'] == 'old'))
    CR = sum((subset['mem_cond'] == 'new') & (subset['old_new'] == 'new'))
    assert (FA + CR) == 32
    
    #Calculate vividness rating by valence and memory condition
    mem_data.loc[val, 'new_vivid_rating'] = subset.loc[subset['mem_cond'] == 'new', 'vividness_rating_response'].mean()
    mem_data.loc[val, 'old_vivid_rating'] = subset.loc[subset['mem_cond'] == 'old', 'vividness_rating_response'].mean()
    mem_data.loc[val, 'hit_vivid_rating'] = subset.loc[(subset['mem_cond'] == 'old') & (subset['old_new'] == 'old'), 'vividness_rating_response'].mean()
    
    #Calculate hit and false alarm rate
    mem_data.loc[val, 'hit_rate'] = hits / (hits + misses)
    mem_data.loc[val, 'FA_rate'] = FA / (FA + CR)
    
    #Calculate signal detection measures
    sd_results = SDT(hits, misses, FA, CR)
    mem_data.loc[val, 'dprime'] = sd_results['dprime']
    mem_data.loc[val, 'Az'] = sd_results['Az']
    mem_data.loc[val, 'beta'] = sd_results['beta']
    mem_data.loc[val, 'c'] = sd_results['c']
    mem_data.loc[val, 'A'] = sd_results['A']
    mem_data.loc[val, 'B'] = sd_results['B']

