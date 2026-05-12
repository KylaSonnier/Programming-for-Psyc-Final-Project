# Programming-for-Psyc-Final-Project

# Data Analysis Explanation
Data Analysis Plan: In this data analysis, I am examining whether increased levels of major depressive episodes is correlated to higher rates of school suspension and expulsion, whether exclusionary school discipline is associated with over representation in arrests, and whether there is a relationship between adolescent mental-health prevalence and juvenile arrests that differences across racial, socioeconomic, and geographic contexts. This analysis will utilze 8 variables from the State-Level Data on Juvenile Delinquency and Violence, Mental-Health and Psychotropic-Medication Related Issues, and School Accountability, United States, 1990-2014 (ICPSR 36775) (Tcherni-Buzzeo, 2019) data set. These variables include adolescent major depressive episodes ages 12-17 (mde1217), suspensions per 1,000 students enrolled at the state-level (suspend), expulsions per 1,000 students enrolled at the state-level (expel), violent-crime arrests under age 18 (jarviol), property-crime arrest under age 18 (jarprop), percentage of Black population (pblack), childhood poverty rates (chpov), and purban (urban population percentage). By investigating this unique combination of variables, this study aims to paint a clearer picture of how schools may serve as a critical crossroads in pathways connecting psychological distress to disproportionate punitive punishment.

# Research Questions
1) Do states with more adolescent major depressive episodes also report higher rates of school suspensions and expulsions? (2) Are higher rates of exclusionary school discipline associated with over representation in arrests relative to adults at the state level? (3) Does the relationship between adolescent mental-health prevalence and juvenile arrests relative to adults differ across contexts of racial, socioeconomic, and geographic marginalization?

# Analyses Run
For RQ1A, state-fixed-effects regression models were estimated to assess the association between adolescent depression prevalence and school discipline outcomes, controlling for unobserved and time-invariant state characteristics. Cluster-robust standard errors at the state level were used to account for within-state dependence across years. Fixed effects models were selected to isolate within-state associations over time while accounting for stable differences between states that could confound cross-sectional comparisons.

For RQ1B, cross-sectional linear regression models were estimated using 2000 data. Because observations were independent across states and heteroskedasticity was plausible, heteroskedasticity-consistent (HC1) robust standard errors were reported.

To examine whether exclusionary school discipline was associated with juvenile-to-adult arrest ratios, panel regression models with state- and year-fixed effects were estimated. Robust standard errors clustered by state were used. Additional robustness checks substituted expulsions for suspensions as the focal predictor.

For RQ3, since the analysis used only 2010 data, fixed effects and clustering were not used. Instead, OLS models with HC1 robust errors were run. Moderation tests used interaction terms between adolescent depression and each contextual variable (poverty, race, urbanicity).

# Key Findings
The state fixed-effects models showed no statistically significant link between adolescent major depressive episode prevalence and suspension or expulsion rates. The state fixed effects absorb most of the variation in this model. Thus, within-state changes in adolescent depression prevalence between 2006 and 2011 were not associated with changes in exclusionary school
discipline practices.

There was no significant association between suspension rates and juvenile-to-adult arrest ratios for violent or property index crimes. Substituting expulsion rates for suspension rates did not change the findings. Year-fixed effects showed a significant decline in juvenile-to-adult ratios 11 between 2000 and 2011, suggesting that the reduction in juvenile justice involvement is independent of school discipline practices.

The cross-sectional moderation analyses revealed a significant interaction between adolescent depression prevalence and urbanicity when predicting juvenile-to-adult violent arrest ratios. This suggests that the association between juvenile arrest over representation 12 and adolescent depression prevalence was strongest in more urban states. In more urban areas,
increased rates of adolescent depression were associated with relatively greater juvenile involvement in violent arrests compared to adults. This associate was weaker or absent altogether in less urban states. This may be because urban environments amplify the relationship between adolescent mental health issues and relative juvenile justice involvement. Neither childhood
poverty nor the percentage of Black residents had a significant interaction with adolescent depression prevalence and urbanicity when predicting juvenile-to-adult violent arrest ratios.

# Required Packages
tidyverse
haven
lmtest
sandwich
interactions
dplyr
rempsyc   
flextable 
scales

# Dependencies
To run this code, you need R version 4.0 or higher.

# File Conversion
The original file is the .sav format. Trying to open the data set in R directly will result in an error. To use the data set in R you must just the function read.sav() to import the data.

# How to Run
Open the .R script file titles "PP Final Data Analysis Project.R". Lines 1 through 10 import necessary R packages. Lines 12 through 13 load in the data set. Lines 15 through 210 isolate variables required for analyses, clean up descriptive statistics, and create a variables table and descriptive statistics tables. Lines 212 through 225 cleans data set to prepare to run analyses. Lines 227 through 292 runs analyses to evaluate research question 1. Lines 294 through 380 runs analyses to evaluate research question 2. Lines 382 through 448 runs analyses to evaluate research question 3. Lines 450 to 480 create and saves visual plots. 
