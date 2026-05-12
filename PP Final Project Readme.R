# Packages
library(tidyverse)
library(haven)
library(lmtest)
library(sandwich)
library(interactions)

# Set working directory to Desktop
setwd("~/Desktop/Columbia/HUDM 5026_Intro to R")

# Load data
dat <- read_sav("Dataset_NIJ_GRANT_2014-R2-CX-0003_DV-IV_3-29-17.sav")

# Variable Names in original dataset
colnames(dat)
View(dat)

# Keep only what you need and convert -9 to NA
dat_clean <- dat %>%
  select(
    state, year,
    mde1217,
    suspend, expel,
    jarviol, jarprop,
    pblack, chpov, purban
  ) %>%
  mutate(across(where(is.numeric), ~ na_if(., -9))) %>%
  mutate(
    state_f = factor(state),
    year_f  = factor(year)
  )

#######################
# Research Question 1 #
#######################
# RQ1A: Depression → discipline (state-year panel with fixed effects)
rq1a_suspend_dat <- dat_clean %>%
  filter(!is.na(mde1217), !is.na(suspend)) %>%   # ensures 2004–2014 + complete
  droplevels()

m_rq1a_suspend <- lm(
  suspend ~ mde1217 + state_f + year_f,
  data = rq1a_suspend_dat
)

coeftest(
  m_rq1a_suspend,
  vcov = vcovCL(m_rq1a_suspend, cluster = ~ state_f, type = "HC1")
)

# 2) Expulsion outcome
rq1a_expel_dat <- dat_clean %>%
  filter(!is.na(mde1217), !is.na(expel)) %>%
  droplevels()

m_rq1a_expel <- lm(
  expel ~ mde1217 + state_f + year_f,
  data = rq1a_expel_dat
)

coeftest(
  m_rq1a_expel,
  vcov = vcovCL(m_rq1a_expel, cluster = ~ state_f, type = "HC1")
)

# RQ1B: Marginalization → discipline (cross-sectional, year 2000)
# 3) Suspension in 2000
rq1b_dat <- dat_clean %>%
  filter(year == 2000, !is.na(suspend), !is.na(pblack), !is.na(chpov))

m_rq1b_suspend <- lm(
  suspend ~ pblack + chpov,
  data = rq1b_dat
)

coeftest(
  m_rq1b_suspend,
  vcov = vcovHC(m_rq1b_suspend, type = "HC1")
)

# 4) Expulsion in 2000
rq1b_dat_expel <- dat_clean %>%
  filter(year == 2000, !is.na(expel), !is.na(pblack), !is.na(chpov))

m_rq1b_expel <- lm(
  expel ~ pblack + chpov,
  data = rq1b_dat_expel
)

coeftest(
  m_rq1b_expel,
  vcov = vcovHC(m_rq1b_expel, type = "HC1")
)

# Optional: Print R-squared/model fit
## coeftest() gives robust SEs/p-values, but not model fit stats
summary(m_rq1b_suspend)$r.squared
summary(m_rq1b_expel)$r.squared

#######################
# Research Question 2 #
#######################
# Build ONE RQ2 dataset #
# RQ2 analysis dataset (panel with complete cases)
rq2_dat <- dat_clean %>%
  filter(!is.na(suspend), !is.na(jarviol), !is.na(jarprop)) %>%
  mutate(
    state_f = droplevels(factor(state)),
    year_f  = droplevels(factor(year))
  )

# Sanity check
rq2_dat %>% summarise(
  n_rows = n(),
  n_states = n_distinct(state_f),
  n_years = n_distinct(year_f),
  year_min = min(as.numeric(as.character(year_f))),
  year_max = max(as.numeric(as.character(year_f)))
)

# RQ2 models (state + year FE, clustered by state) #
# Suspension -> Violent arrests
m_rq2_viol <- lm(jarviol ~ suspend + state_f + year_f, data = rq2_dat)

coeftest(
  m_rq2_viol,
  vcov = vcovCL(m_rq2_viol, cluster = ~ state_f, type = "HC1")
)

# Suspension -> Property arrests
m_rq2_prop <- lm(jarprop ~ suspend + state_f + year_f, data = rq2_dat)

coeftest(
  m_rq2_prop,
  vcov = vcovCL(m_rq2_prop, cluster = ~ state_f, type = "HC1")
)

# Optional robustness: use expulsion instead of suspension
rq2_expel_dat <- dat_clean %>%
  filter(!is.na(expel), !is.na(jarviol), !is.na(jarprop)) %>%
  mutate(
    state_f = droplevels(factor(state)),
    year_f  = droplevels(factor(year))
  )

m_rq2_viol_expel <- lm(jarviol ~ expel + state_f + year_f, data = rq2_expel_dat)
coeftest(
  m_rq2_viol_expel,
  vcov = vcovCL(m_rq2_viol_expel, cluster = ~ state_f, type = "HC1")
)

m_rq2_prop_expel <- lm(jarprop ~ expel + state_f + year_f, data = rq2_expel_dat)
coeftest(
  m_rq2_prop_expel,
  vcov = vcovCL(m_rq2_prop_expel, cluster = ~ state_f, type = "HC1")
)

# Confirm years in RQ2 Dataset
table(rq2_dat$year)

# Confirm Which States Were Dropped From RQ2 Dataset
sort(unique(rq2_dat$state)) |> length()
sort(unique(rq2_dat$state))[1:10]  # quick peek
setdiff(sort(unique(dat_clean$state)), sort(unique(rq2_dat$state)))

# Quick way to diagnose exactly which state is missing in which year
rq2_dat %>%
  count(year, state) %>%
  count(year)   # Examine number of states represented per year

# Most direct “who’s missing per year?” check
all_states <- sort(unique(rq2_dat$state))

rq2_dat %>%
  group_by(year) %>%
  summarise(
    missing_states = list(setdiff(all_states, sort(unique(state)))),
    n_states = n_distinct(state)
  )

rq2_dat %>%
  group_by(year) %>%
  summarise(
    missing_state = setdiff(all_states, unique(state)),
    n_states = n_distinct(state)
  )

#######################
# Research Question 3 #
#######################
# Cross-sectional (2010): use HC robust SEs instead of clustering
# RQ3 dataset (complete cases for variables used)
rq3_dat <- dat_clean %>%
  filter(
    year == 2010,
    !is.na(mde1217),
    !is.na(jarviol),
    !is.na(pblack),
    !is.na(chpov),
    !is.na(purban)
  )

# Sanity Check
rq3_dat %>% summarise(
  n_states = n_distinct(state),
  n_years  = n_distinct(year)
)
table(rq3_dat$year)

# Mean-center moderators
rq3_dat <- rq3_dat %>%
  mutate(
    pblack_c = pblack - mean(pblack, na.rm = TRUE),
    chpov_c  = chpov  - mean(chpov,  na.rm = TRUE),
    purban_c = purban - mean(purban, na.rm = TRUE)
  )

# RQ3a: Depression × Poverty → Violent arrests
m_rq3_pov_viol <- lm(
  jarviol ~ mde1217 * chpov_c,
  data = rq3_dat
)

coeftest(
  m_rq3_pov_viol,
  vcov = vcovHC(m_rq3_pov_viol, type = "HC1")
)

# RQ3b: Depression × Race → Violent arrests
m_rq3_race_viol <- lm(
  jarviol ~ mde1217 * pblack_c,
  data = rq3_dat
)

coeftest(
  m_rq3_race_viol,
  vcov = vcovHC(m_rq3_race_viol, type = "HC1")
)

# RQ3c: Depression × Urbanicity → Violent arrests
m_rq3_urban_viol <- lm(
  jarviol ~ mde1217 * purban_c,
  data = rq3_dat
)

coeftest(
  m_rq3_urban_viol,
  vcov = vcovHC(m_rq3_urban_viol, type = "HC1")
)

# Optional: replicate with property arrests (strong but optional)
lm(jarprop ~ mde1217 * chpov_c, data = rq3_dat)
lm(jarprop ~ mde1217 * pblack_c, data = rq3_dat)
lm(jarprop ~ mde1217 * purban_c, data = rq3_dat)

# Plot 1 for RQ3
interact_plot(
  m_rq3_urban_viol,
  pred = mde1217,
  modx = purban_c,
  plot.points = TRUE,
  interval = TRUE,
  int.width = 0.95,
  x.label = "Adolescent Major Depressive Episodes (%)",
  y.label = "Juvenile-to-Adult Violent Arrest Ratio",
  legend.main = "Urbanicity"
)

# Plot 2 Significant year effects RQ2
rq2_dat %>%
  group_by(year) %>%
  summarise(mean_jarviol = mean(jarviol, na.rm = TRUE)) %>%
  ggplot(aes(x = year, y = mean_jarviol)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  labs(
    x = "Year",
    y = "Mean Juvenile-to-Adult Violent Arrest Ratio",
    title = "Trends in Juvenile-to-Adult Violent Arrest Ratios Over Time"
  ) +
  theme_minimal()

# Save Plots
ggsave("rq3_urbanicity_interaction.png", width = 8, height = 6)

ggsave("rq2_violent_arrest_trends.png", width = 8, height = 6)
