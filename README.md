# sta220-dashboard_education
Sta220 Final Project Dashboard

## What is this?
This is the code for a dashboard made to help NJ Public High School
administrators make decisions about their schools. These decisions are
whether to increase the amount of teachers, or to increase the amount
of budget the school has.

## Where did the data come from?
Raw NJSLA test scores were collected from nj.gov's School Year Assesment
Reports: https://www.nj.gov/education/assessment/results/reports/
2425/index.shtml. Select the links Grade 9 under English, Algebra II
under Mathematics, and Grade 11 under Science. The NJSLA is a statewide
test that measures how well students are meeting the New Jersey Student
Learning Standards.

Cost Per Pupil was collected from nj.gov's User_Friendly 
Budget page under the Department of Education: https://www.nj.gov/
education/budget/ufb/2526/. Click Advertised Per Pupil Cost Calculations.

Student to faculty ratios were found on nj.gov's school performance reports page under
the Department of Education: https://www.nj.gov/education/spr/download/. Select School
under the 2024-2025 Performance Reports Database - Excel description. Go to the tab
StudentToStaffRatios. These are full time teachers, so our results could exclude
substitutes, part time teachers, or teaching aids.

Median Household income was found in the US Census Bureau Website under table 
B19013, Median household income over the past 12 months:
https://data.census.gov/table?q=B19013&g=040XX00US34,34$0600000
Click the button to download the table.

Population Density was found from the department of labor website:
https://www.nj.gov/labor/labormarketinformation/assets/PDFs/dmograph/est/mcd/density.xlsx
Pasting the link itself will download the data.

The school to town lookup table is from the NJDOE CDS data:
https://www.nj.gov/education/sleds/keydocs/ Click the link titled
County District School (CDS) list (Excel). The data is under CDS codes.

The municipality code lookup table is found from the NJOIT open data
center: https://data.nj.gov/Reference-Data/Municipalities-of-New-Jersey
/k9xb-zgh4/about_data. Click export and download the csv file. 

This product uses the Census Bureau Data API but is not endorsed or certified by the Census Bureau.
This product uses NJ State Data but is not endorsement, recommended, or favored by the State of
New Jersey, its officer, employees, or agents.
## How do I run it?
Run the scripts in order, from 1-6.

## What does each script do?
01_import_schools.R imports the data for budget per student,
standardized test scores, and student to teacher ratios. It also
cleans them slightly to ensure that only data that we need is there.
02_import_towns.R imports the data for median income and population
densisty.It also=cleans them slightly to ensure that only data that 
we need is there.
03_merge_schools.R merges the school data from 01_import_schools together
and creates a new score that combines english, math, and science scores into
one score using z-scores.
04_merge_towns.R merges the median income and population density.
05_town_to_school_merge.R merges the two merged data from scripts 03 and 04
into one table. We do this with two different lookup tables.
app.R creates an app that is able to show test scores vs budget per student
or students per teacher. You can also put controls to restrict to schools and 
towns that are similar to one you are interested in.

## What is in each folder?
data/: raw files, never edited by hand, as well as edited files.
scripts/: run in order by number.
output/: made by the scripts.
app/: the data and scripts needed to create the dashboard

## Who made it, and when was it last updated?
Ryan Zimmerman, 12/04/2026

## Manually Curating Data for R scripts
__clean_test_scores for Algebra 2, 9th grade English,__
__and 11th grade Science were created by:__
Delete the first two lines in the excel sheet. The first two rows
of each sheet was only the instructions on how to read the table
and a couple of notes. 

Keep only columns that pertain to physical scores in test score 
data. So we get rid of:
Registered to Test
Not Tested
Valid Scores

Rename Columns
Rename all columns in test scores to be in snake case

__For student to teacher ratios, we did a similar thing:__
Delete the first three lines in the excel sheet. The first rows
of each sheet was only the instructions on how to read the table
and a couple of notes. Also, the last row contained a cell that had
"end of worksheet" in it that was also deleted

Keep only columns that pertain to student to teacher ratios.
So we get rid of all the ratios not related to teachers or admins

Rename Columns
Rename all columns to be in snake case

__school to town lookup table__
Delete the first line in the sheet as it is an explanation line.
Delete the last 2 rows which are statewide data. Delete the column
of choice school because it is not needed. Also switched names to snakecase.

__clean_median_income __
Created by getting rid of the first row which were only labels, then
deleting the last column because the margin of error was not needed. 

Then we changed the names to snake case.

__clean_population_density__
Created by eliminating the first four rows
of the sheet, along with the seventh column because it was empty. 

Then there was also extra writing at the bottom that was not in the table,
so that was deleted. 

Then again, we change the column names to snake case,
tweaking them slightly to be more descriptive.

__clean_school_town_lookup__
Delete first row of the sheet which is just instructions and 
explanations, along with 2 statewide rows at the bottom.

Change to snake case and add better names.

Delete columns not needed.

__clean_municipality_code_lookup__
Change to snake case and add better names.

Delete columns not needed.

*Note: For student to teacher ratios and the town school lookup table, 
the original sheet contained too much data to fit into an excel sheet, 
so the raw data in the files is only the sheet that pertains to what we used.

#Mistakes in the data and Assumptions
__Mistakes in the Data__
We removed some mistakes from the data. Specifically, we removed 8 schools
from the data in the merge schools script. Two had very high budget per student values
and 6 had very high students per teacher values. 

The two high budget per student values had no scores to go with them, 
so they could be dropped. They did not have the important data that 
mattered to us.

The other 6 were able to be shown that the student per teacher value was
incorrect. I have listed them below with their student per teacher value 
if you, the reader, would like to check them yourself:
Mccorristin Charter School - 120
Bergen County Institute For Science And Technology - 95
Hunterdon County Academies - 93
Lead Charter School - 49
Camden Prep, Inc. - 48
Academy Of Career And Technical Education - 41
This leaves us with a more compact graph that is easily visible. I'm sure there
are other inaccuracies in the data, but I cannot go through them all by hand to 
make sure. 

__Assumptions__
We assume that for schools that take multiple towns into them, that all the towns
in the area are similar. We only show the median income and population density for 
the town the school is physically located in. 