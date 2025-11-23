#Analysis of behavioral memory variables for EmoRecap2
#
#Author: Eric Fields
#Version Date: 7 November 2025

#Copyright (c) 2025, Eric Fields
#All rights reserved.
#This code is free and open source software made available under the 3-clause BSD license.

library(MBESS)
library(readxl)
library(moments)
library(readr)
library(dplyr)
library(tidyr)
library(tidyselect)
library(tidyverse)
library(rstatix)

#Load Wilcox robust functions
#Wilcox, R. R. (2016). Introduction to Robust Estimation and Hypothesis Testing (4th ed.). Waltham, MA: Elsevier.
#https://dornsife.usc.edu/labs/rwilcox/software/
if (!exists("yuen")) {
  source("C:/Users/E_FIELDS2/Documents/ECF/Coding/R/Rallfun-v45.txt")
}

main_dir <- "C:/Users/E_FIELDS2/Documents/ECF/Research/EmoRecap2/DATA"

setwd(file.path(main_dir, "stats", "behavioral"))

#Set default contrast to deviation coding
options(contrasts = rep("contr.sum", 2))


contr.simple <- function(n_levels) {
  #Create simple coding matrix for a variable with n_levels
  #See: https://stats.idre.ucla.edu/r/library/r-library-contrast-coding-systems-for-categorical-variables/
  n_predictors <- n_levels - 1
  c <- contr.treatment(n_levels) - matrix(rep(1/n_levels, n_levels*n_predictors), ncol=n_predictors)
  return(c)
}



################################### IMPORT DATA ###################################

#Get list of usable subjects
use_codes <- c("YES", "PROBABLY", "MAYBE")
data_log <- read_excel(file.path(main_dir, "EmoRecap2_EEG_DataLog.xlsx"))
use_subs <- data_log[data_log[["Usable"]] %in% use_codes, ][["Sub_ID"]]
N <- length(use_subs)

#Import data
data <- read_csv("EmoRecap2_behav_subavg_long.csv")

#Get only usable subjects
data <- data[data$sub_id %in% use_subs, ]

#Set factors and contrast schemes
data$valence <- factor(data$valence, levels=c("NEU", "POS", "NEG"))
contrasts(data$valence) <- contr.simple(nlevels(data$valence))

#Which columns represent dependent variables for analysis
DVs <- colnames(data)[-1:-2]


############################# DESCRIPTIVE STATISTICS #############################

desc_table <- data.frame()
for (DV in DVs) {
  for (val in c("NEU", "POS", "NEG")) {
    dat <- data[data$valence==val, ][[DV]]
    rowname <- sprintf("%s: %s", DV, val)
    desc_table[rowname, "M"] <- mean(dat)
    desc_table[rowname, "SD"] <- sd(dat)
    desc_table[rowname, "skew"] <- skewness(dat)
    desc_table[rowname, "kurtosis"] <- kurtosis(dat) - 3
    desc_table[rowname, "min"] <- min(dat)
    desc_table[rowname, "25th"] <- quantile(dat, .25)
    desc_table[rowname, "median"] <- median(dat)
    desc_table[rowname, "75th"] <- quantile(dat, .75)
    desc_table[rowname, "max"] <- max(dat)
    desc_table[rowname, "trim_mean"] <- mean(dat, trim=0.2)
    desc_table[rowname, "sw"] <- winsd(dat,tr=0.2)
    desc_table[rowname, "MAD"] <- mad(dat)
  }
}

write.csv(desc_table, "results/EmoRecap2_behavioral_descriptives.csv")


######################## TEST VALENCE EFFECTS ON ALL DVS ########################

all_results <- data.frame()
for (i in 1:length(DVs)) {
  
  DV <- DVs[i]
  
  #Calculate ANOVA
  anova_result <- anova_test(data, dv=all_of(DV), wid=sub_id, within=valence)
  anova_table <- get_anova_table(anova_result, correction="GG")
  
  #Calculate pairwise follow-ups
  sp <- sqrt(mean((data %>% group_by(valence) %>% summarize_at(DV, list(variance=var)))$variance))
  anova_table[1, 'sp'] <- sp
  #POS - NEU
  t_results <- t.test(data[data$valence=="POS", ][[DV]], data[data$valence=="NEU", ][[DV]], paired=TRUE)
  anova_table[1, 'Mdiff_POS-NEU'] <- t_results$estimate
  anova_table[1, 'd_POS-NEU'] <- t_results$estimate / sp
  anova_table[1, 'p_POS-NEU'] <- t_results$p.value
  #NEG - NEU
  t_results <- t.test(data[data$valence=="NEG", ][[DV]], data[data$valence=="NEU", ][[DV]], paired=TRUE)
  anova_table[1, 'Mdiff_NEG-NEU'] <- t_results$estimate
  anova_table[1, 'd_NEG-NEU'] <- t_results$estimate / sp
  anova_table[1, 'p_NEG-NEU'] <- t_results$p.value
  #POS - NEU
  t_results <- t.test(data[data$valence=="NEG", ][[DV]], data[data$valence=="POS", ][[DV]], paired=TRUE)
  anova_table[1, 'Mdiff_NEG-POS'] <- t_results$estimate
  anova_table[1, 'd_NEG-POS'] <- t_results$estimate / sp
  anova_table[1, 'p_NEG-POS'] <- t_results$p.value
  
  if (i == 1) {
    all_results = anova_table
  } else {
    all_results[i, ] <- anova_table
  }
  all_results[i, 'Effect'] <- DV
  
}

write.csv(all_results, "results/EmoRecap2_behavioral_ANOVA.csv", row.names=FALSE)

