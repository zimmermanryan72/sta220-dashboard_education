
#Import tidyverse, read excel, and dplyr
library(tidyverse)
library(readxl)
library(dplyr)

#Import the semi-cleaned median income and Population density data

median_income <- read_xlsx(
  "data/clean_median_income.xlsx",
  na = c("-")
)

population_density <- read_xlsx(
  "data/clean_population_density.xlsx",
  na = c("")
)

#Now we need to clean up population density It has some blank rows
#and some rows that are county numbers. So we filter those out.
population_density <- population_density |> 
  filter(!is.na(minor_civil_division_code)) |> 
  filter(minor_civil_division_code != "00000")

#Create a new column in population density that determines
#if a town is rural, suburban, or urban. We first have to convert
#population density to household density. We divide by 2.5, which is 
#the average persons per household in america. Then we separate into
#the three city types based on the Pew Research Center
population_density <- population_density |> 
  mutate(household_density_2025 = estimate_population_density_2025/2.5)

population_density <- population_density |> 
  mutate(city_type = case_when(
    household_density_2025<106 ~ "rural",
    household_density_2025>1314 ~ "urban",
    .default = "suburban"
  ))

#Select only the columns that we find important
population_density <- population_density |> 
  select("county_code", "minor_civil_division_code", "area_name", "city_type")
median_income <- median_income |> 
  select("geographic_area_name", "estimated_median_income")


#Save
write_csv(population_density, "data/population_density.csv")

write_csv(median_income, "data/median_income.csv")