
#Import tidyverse, readxl, and dplyr
library(tidyverse)
library(readxl)

library(dplyr)

#Import Data from school and towns and the lookup table to merge the two

towns <- read.csv("data/towns.csv")

schools <- read.csv("data/school_data.csv")

town_to_school_lookup <- read_xlsx("data/clean_school_town_lookup.xlsx")

municipality_lookup <- read_xlsx("data/clean_municipality_code_lookup.xlsx")

#Now we need to merge the municipality lookup to the towns
#so that we can eventually merge it to the town to school lookup.
#However, we need to make the names match first, and have the same
#county key to match up with. 
towns <- towns |> 
  mutate(county_name = case_when(
    county_code == 1 ~ "Atlantic County",
    county_code == 3 ~ "Bergen County",
    county_code == 5 ~ "Burlington County",
    county_code == 7 ~ "Camden County",
    county_code == 9 ~ "Cape May County",
    county_code == 11 ~ "Cumberland County",
    county_code == 13 ~ "Essex County",
    county_code == 15 ~ "Gloucester County",
    county_code == 17 ~ "Hudson County",
    county_code == 19 ~ "Hunterdon County",
    county_code == 21 ~ "Mercer County",
    county_code == 23 ~ "Middlesex County",
    county_code == 25 ~ "Monmouth County",
    county_code == 27 ~ "Morris County",
    county_code == 29 ~ "Ocean County",
    county_code == 31 ~ "Passaic County",
    county_code == 33 ~ "Salem County",
    county_code == 35 ~ "Somerset County",
    county_code == 37 ~ "Sussex County",
    county_code == 39 ~ "Union County",
    county_code == 41 ~ "Warren County"
    )
  )

towns <- towns |> 
  mutate(town = area_name |> 
    str_to_lower() |>
    str_squish() |>
    str_replace(" city city$", " city")
  )

municipality_lookup <- municipality_lookup |> 
  mutate(town = municipality_name_id |> 
           str_to_lower() |>
           str_squish() |>
           str_replace(" city city$", " city")
  )

#Now we can complete the join. Just check the anti-join first
towns |> 
  anti_join(municipality_lookup, by = c("county_name", "town"))
municipality_lookup |> 
  anti_join(towns, by = c("county_name", "town"))

#There are two that don't match perfectly, but we can fix
#those by hand below.
towns <- towns |> 
  mutate(town2 =
    case_when(
      town == "south orange village township" ~ "south orange village",
      town == "peapack and gladstone borough" ~ "peapack-gladstone borough",
      .default = town
    )
  )

#Check again.
towns |> 
  anti_join(municipality_lookup, by = c("county_name", "town2" = "town"))
municipality_lookup |> 
  anti_join(towns, by = c("county_name", "town" = "town2"))

#Everything looks good, so complete the merge
town_muni_codes <- towns |> 
  left_join(municipality_lookup, by = c("county_name", "town2" = "town"))

#Now we should just be able to merge on the municipal codes with the
#school to town lookup table. However, the codes in the town data are characters
#and we need them to be double. So change to double and then check the anti-joins
town_muni_codes <- town_muni_codes |> 
  mutate(
    municipal_code = as.double(municipality_code)
  )

town_muni_codes |> 
  anti_join(town_to_school_lookup, by = "municipal_code")
town_to_school_lookup |> 
  anti_join(town_muni_codes, by = "municipal_code")

#They match up perfectly, so we can complete the merge
town_lookup <- town_to_school_lookup |> 
  left_join(town_muni_codes, by = "municipal_code")

#Clean up the table to only the columns we want and rename them.
#Also, because some cities have the same district, we can remove
#duplicates of the same district.
town_lookup <- town_lookup |> 
  select("county_code.x", "county_name.y", "district_code", "district_name", 
         "city_type", "estimated_median_income") |> 
  rename(
    county_code = county_code.x,
    county_name = county_name.y
  ) |> 
  distinct(district_code, .keep_all = TRUE)

#Now we can finally merge the town data to the school data.
#One final time, check the anti-join
town_lookup |> 
  anti_join(school_data, by = "district_code")
school_data |> 
  anti_join(town_lookup, by = "district_code")


#All the towns in the first anti-join have districts,
#but do not have high schools. Since we only care about
#high schools, these can be ignored. All the schools in the 
#second anti join are schools that are not associated with 
#a town. These are magnet or county vocational schools. 
#These can be dropped for the town data because we only 
#want the town data for the public high schools in a town. 
#Therefore, we can complete the merge of towns onto schools.
finished_data <- school_data |> 
  left_join(town_lookup, by = "district_code")

#We need to make median income a number instead of a string.
#To do this, we need to set 250000+ to 250000 and then covert
#to the double.
finished_data <- finished_data |> 
  mutate(median_income = 
    as.double(if_else(estimated_median_income =="250,000+", "250000", estimated_median_income))         
  )

#Last thing to do is select only columns that we are
#interest in and rename to better names.
finished_data <- finished_data |> 
  select("school_name.x", "Math", "English", "Science", "All (Adjusted to be on the same scale)", 
         "budget_per_pupil", "students_per_teacher", "county_name", "city_type", 
         "median_income") |> 
  rename(
    school_name = school_name.x
  )


#Save to app data so we can use it in the app.
write_csv(finished_data, "app/data/finished_data.csv")