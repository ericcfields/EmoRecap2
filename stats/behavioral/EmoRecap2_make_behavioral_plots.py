# -*- coding: utf-8 -*-
"""
Make bar graphs of memory results for EmoRecap2

Author:Eric Fields
Version Date: 26 March 2026
"""

from os.path import join
import numpy as np
import pandas as pd
import scipy.stats as sps
import matplotlib.pyplot as plt
import seaborn as sns

main_dir = r'C:\Users\E_FIELDS2\Documents\ECF\Research\EmoRecap2\DATA'


#%% IMPORT DATA

sdata = pd.read_csv(join(main_dir, 'stats', 'behavioral', 'EmoRecap2_behav_subavg_long.csv'))

#drop unusable participants
data_log = pd.read_excel(join(main_dir, 'EmoRecap2_EEG_DataLog.xlsx'))
use_status = ['YES', 'PROBABLY', 'MAYBE']
use_subs = data_log.loc[data_log['Usable'].isin(use_status), 'Sub_ID']
sdata = sdata[sdata['sub_id'].isin(use_subs)]



#%% MAKE BAR GRAPHS

DVs = {'valence_resp': 'valence rating',
       'val_accuracy': 'valence accuracy',
       'new_vivid_rating': 'vividness rating of new items',
       'old_vivid_rating': 'vividness rating of old items',
       'hit_vivid_rating': 'vividness rating of hits',
       'hit_rate': 'hit rate',
       'FA_rate': 'false alarm rate',
       'dprime': 'd′ (discriminability)',
       'Az': 'AUC',
       'beta': 'ϐ (response bias)',
       'c': 'c (response bias)',
       'A': 'A (non-parametric discriminability)',
       'B': 'B (non-parametric response bias)'}

for DV in DVs:
    
    #Check assumptions
    print('####### %s #######' % DV)
    print('SKEW')
    print(sdata[['valence', DV]].groupby('valence').skew())
    print('KURTOSIS')
    print(sdata[['valence', DV]].groupby('valence').aggregate(sps.kurtosis))
    
    plt.figure()
    
    fig = sns.boxplot(data=sdata, x='valence', y=DV, hue='valence',
                      palette=['dimgray', 'cornflowerblue', 'firebrick'],
                       whis=(5, 95), fliersize=0, showmeans=True,
                       meanprops={'marker': 's',
                                  'markerfacecolor':'lime',
                                  'markeredgecolor':'lime',
                                  'markersize':'6'})
    
    sns.stripplot(x='valence', y=DV, hue='valence',
                  palette=['dimgray', 'cornflowerblue', 'firebrick'],
                  edgecolor='darkgray', linewidth=1,
                  data=sdata, dodge=False, alpha=0.6, ax=fig)
    
    #Labels
    plt.xlabel('')
    plt.ylabel(DVs[DV])
    plt.rcParams.update({'font.size': 14})
    
    #Y-axis range
    if DV in ['hit_rate', 'FA_rate', 'val_accuracy']:
        plt.yticks(np.arange(0, 1.01, 0.2))
    elif DV == 'valence_resp':
        plt.yticks(np.arange(-3, 3.01, 1))
    elif DV in ['new_vivid_rating', 'old_vivid_rating', 'hit_vivid_rating']:
        plt.yticks(np.arange(0, 3.01, 1))
    elif DV in ['Az', 'A']:
        plt.yticks(np.arange(0.5, 1.01, 0.1))
    elif DV == 'dprime':
        plt.yticks(np.arange(0, 5, 0.5))
    elif DV == 'c':
        plt.yticks(np.arange(-1.5, 1.51, 0.5))
        
        
    plt.show()
    
    plt.savefig(join(main_dir, 'stats', 'behavioral', 'plots', '%s.tif' % DV), dpi=1000, bbox_inches='tight')
    
    plt.close()
