
#Import tidyverse and dplyr
library(tidyverse)
library(dplyr)


#Import the cleaned files from script 2
population_density <- read.csv("data/population_density.csv")

median_income <- read.csv("data/median_income.csv")

#Now we can merge these by name because they have the same
#format. However, in median income, we need to get rid of
#the state. So we use a sub function.
median_income$geographic_area_name <- sub("^([^,]*,[^,]*),.*", "\\1", median_income$geographic_area_name)

#Another problem we run into is that there are multiple towns 
#with the same name.We can solve this by adding the county to 
#the end of the towns in population density. Use a case_when.
population_density <- population_density |> 
  mutate(geographic_area_name = case_when(
    county_code == 1 ~ paste0(area_name, ", Atlantic County"),
    county_code == 3 ~ paste0(area_name, ", Bergen County"),
    county_code == 5 ~ paste0(area_name, ", Burlington County"),
    county_code == 7 ~ paste0(area_name, ", Camden County"),
    county_code == 9 ~ paste0(area_name, ", Cape May County"),
    county_code == 11 ~ paste0(area_name, ", Cumberland County"),
    county_code == 13 ~ paste0(area_name, ", Essex County"),
    county_code == 15 ~ paste0(area_name, ", Gloucester County"),
    county_code == 17 ~ paste0(area_name, ", Hudson County"),
    county_code == 19 ~ paste0(area_name, ", Hunterdon County"),
    county_code == 21 ~ paste0(area_name, ", Mercer County"),
    county_code == 23 ~ paste0(area_name, ", Middlesex County"),
    county_code == 25 ~ paste0(area_name, ", Monmouth County"),
    county_code == 27 ~ paste0(area_name, ", Morris County"),
    county_code == 29 ~ paste0(area_name, ", Ocean County"),
    county_code == 31 ~ paste0(area_name, ", Passaic County"),
    county_code == 33 ~ paste0(area_name, ", Salem County"),
    county_code == 35 ~ paste0(area_name, ", Somerset County"),
    county_code == 37 ~ paste0(area_name, ", Sussex County"),
    county_code == 39 ~ paste0(area_name, ", Union County"),
    county_code == 41 ~ paste0(area_name, ", Warren County")
  )
  )

#Now we need to check the anti-joins. There are only 4 lines that don't line up
#for the first anti-join, and none for the second. The 4 for the first are all 
#empty explaining rows, so we can ignore them. We should join median income
#to population density so these explainer rows get dropped. 
median_income |> 
  anti_join(population_density, by = "geographic_area_name")
population_density |> 
  anti_join(median_income, by = "geographic_area_name")

#Complete the Merge
towns <- population_density |> 
  left_join(median_income, by = "geographic_area_name")

#Save
write_csv(towns, "data/towns.csv")