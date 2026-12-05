
#Import Shiny and Tidyverse
library(shiny)
library(tidyverse)


# The Data ---------------------------------------------------------------------------------------

#Import the data from script 05.
finished_data <- read_csv("data/finished_data.csv")

# The UI (what the reader sees) ------------------------------------------------------------------

ui <- fluidPage(

  titlePanel("Administrative Decisions and their affects on Standardized State Test Scores"),
  p("For: High School Administrators"),
  p("The decision: Should we make change in our District to increase Test Scores? Should we increase
  the number of teachers? Should we increase our yearly budget? Compare to school statewide or Schools
  that are similar to yours."),

#Set a control for which scores the user would like to look at
  selectInput(inputId = "score_input", label = "Which NJSLA scores do you want to look at:", 
              choices = c("All (Adjusted to be on the same scale)", "English", "Math", "Science")),

#Set a control for which type of city you would like to look at
  checkboxGroupInput(inputId = "city_types_input", label = "Urban, Suburban, or Rural of School's city:", 
                     selected = c("Urban", "Suburban", "Rural"),
                     choiceNames = c("Urban", "Suburban", "Rural"),
                      choiceValues = c("Urban", "Suburban", "Rural")),

#Set a control for the median income you would like to look at.
#The min and the max were found my manually inspecting the dataset
  sliderInput("median_income_input", "Median Income of School's city:", 
              min = 35000, max = 250000, value = c(35000,250000), step = 5000),

  h3("Figure 1. Budget Per Student and Test Scores"),
  plotOutput(outputId = "fig_1"),
  p("The Figure shows how a budget could affect test scores."),

  h3("Figure 2. Amount of Students per Teacher and Test Scores"),
  plotOutput(outputId = "fig_2"),
  p("The Figure shows how different student to teacher ratios could affect test scores."),

  h3("What this dashboard cannot tell you"),
  p("Data can not show teacher or admin salaries, which would be valueable to know if you are planning
    a budget.")

)

# The Server (how the figures are made) ----------------------------------------------------------

server <- function(input, output) {

  figure_data <- reactive({
    finished_data |> 
      filter(city_type %in% input$city_types_input) |> 
      filter(median_income >= input$median_income_input[1]) |> 
      filter(median_income <= input$median_income_input[2])
  })
  
  output$fig_1 <- renderPlot({

    ggplot(figure_data(), aes(x = budget_per_pupil, y = .data[[input$score_input]], colour = city_type)) +
      geom_point() +
      geom_smooth(aes(group = 1), method = "lm", se = FALSE, color = "black") +
      labs(
        subtitle = "One Dot is one NJ Highschool",
        x = "Budget per Student in 2025 (Dollars)",
        y = "Mean Test Score in 2025", 
        caption = "Sources: nj.gov Department of Education for 2025 budget per student and for 2025 test scores\n
        For adjusted test scores, the number was found by adding together three numbers: For math, science, and\n
        english, the mean was subtracted from the score for each school and divided by the standard deviation"      
        ) +
      theme_minimal()
  })

  output$fig_2 <- renderPlot({

    ggplot(figure_data(), aes(x = students_per_teacher, y = .data[[input$score_input]], colour = city_type)) +
      geom_point() +
      geom_smooth(aes(group = 1), method = "lm", se = FALSE, color = "black") +
      labs(
        subtitle = "One Dot is one NJ Highschool",
        x = "Number of Students for each Teacher",
        y = "Mean Test Score in 2025", 
        caption = "Sources: nj.gov Department of Education for 2025 student to teacher ratio and for test scores\n
        For adjusted test scores, the number was found by adding together three numbers: For math, science, and \n
        english, the mean was subtracted from the score for each school and divided by the standard deviation"
      ) +
      theme_minimal()
  })

}


# Run the App ------------------------------------------------------------------------------------

shinyApp(ui = ui, server = server)