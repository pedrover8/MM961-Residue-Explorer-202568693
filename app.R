# install.packages(c("shiny",
#                    "shinydashboard",
#                    "tidyverse",
#                    "ggiraph",
#                    "nortest",
#                    "devtools",
#                    "shinycssloaders"))
# 
# devtools::install_github("ewenme/shinya11y")
# install.packages("devtools")


library(shiny)
library(shinydashboard)
library(tidyverse)
library(ggiraph)
library(shinya11y)
library(shinycssloaders)


# Load the functions provided by the ThinTin Toy Traders statistician

source("functions.R")


# ============================================================
# 1. USER INTERFACE (UI) - what the analyst sees
# ============================================================

ui <- dashboardPage(                                           #Week 2 - Section 2.11 - Full Worked Example
  
  #Define HTML browser tab title
  title = "Residue Explorer - ThinTin Toy Traders",            #?dashboardPage (title = NULL, a title to display in the browser's title bar)

  
  #Define the header title
  dashboardHeader(                                             #Week 2 - Section 2.8 - Header contents
    title = "Residue Explorer",
    titleWidth = 300
  ),
   
#---------------------------------  
  
  dashboardSidebar(                                            #Week 2 - Section 2.9 - Customising the sidebar
    width = 300,                                               #all *Input functions can be used in the sidebar (Section 2.9 - Sidebar Inputs)
   
    #Input file
       fileInput(inputId = "file",                             #create the input panel to upload a dataset (see ?fileInput)
              label = "Upload residue data (CSV)",
              accept = ".csv",                                 #gives the browser a hint as to the type of file
              buttonLabel = "Browse...",
              placeholder = "No file selected"),                               
    
    
       # Display disabled selectors before uploading a CSV
       
       conditionalPanel(
         condition = "!output.file_uploaded",
         
         tags$fieldset(                             # creates an HTML container that groups related input fields
           disabled = "disabled",
           
           selectInput(
             inputId = "product_placeholder",
             label = "Select product",
             choices = "Select product",
             selectize = FALSE
           ),
           
           dateRangeInput(
             inputId = "dates_placeholder",
             label = "Reporting period",
             start = NA,
             end = NA
           )
         )
       ),
       
       # Display active selectors after uploading a CSV
       
       conditionalPanel(
         condition = "output.file_uploaded",
         
         uiOutput("product_ui"),
         
         uiOutput("dates_ui")
       ),
       
       
    tags$div(                                                  #tags$div is a text container (Week 1 - Section 1.5 - textOutput)
      style = "padding-left: 14px;
               margin-top: 30px;
               font-weight: bold;
               font-size: 22px;
               color: #2F7F7B;",
      "Specification limits"
      ),
    
    numericInput(inputId = "run_threshold",                    #numeric input control, \u00B5 replaces the microgram symbol mu
                 label = "Run threshold (\u00B5g per part)",   
                 value = 70,
                 min = 0),
    
    numericInput(inputId = "single_threshold",                #numeric input control, \u00B5 replaces the microgram symbol mu
                 label = "Single-result threshold (\u00B5g per part)",
                 value = 140,
                 min = 0),
    
    numericInput(inputId = "run_length",                       #numeric input control
                 label = "Minimum consecutive results",
                 value = 3,
                 min = 1,
                 step = 1)
  ),
    
#---------------------------------    
    
  dashboardBody(                                                #Week 2 - Section 2.10 - Customising the Body
    
    # Activate accessibility testing tool
    #use_tota11y(),
    
    #Specify the language
    tags$html(lang = "en"),                                     #Week 4 - Section 4.5 - Language
    
    #Provide a description of the application for SEO (Search Engine Optimization)
    tags$head(
      tags$meta(
        name = "description",                                         #Identifies the type of metadata
        content = "An interactive dashboard for analysing residue     #Provides the actual description
        measurements, identifying results requiring investigation 
        and exploring statistical summaries."
      )
    ),
    
    
    # Week 4, section 4.6: CSS belongs INSIDE dashboardBody().
    tags$head(tags$style(HTML("
    
    /* Font: Nunito */
    
    @import url('https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700&display=swap');

    body,
    h1, h2, h3, h4, h5, h6,
    .skin-blue .main-header .logo,
    .box-title,
    label,
    input,
    button,
    select,
    textarea {
        font-family: 'Nunito', Arial, sans-serif;
        }

    
    /*Primary colour: Nursery Teal, #2F7F7B, for the header*/
    
    .skin-blue .main-header .logo,
    .skin-blue .main-header .logo:hover,
    .skin-blue .main-header .navbar
    {
    background-color: #2F7F7B;
    color: #fff;
    border-bottom: 0 solid transparent;
    }

    
    .skin-blue .main-header .navbar .sidebar-toggle:hover       /* lighter color for the toggle hover effect*/
    {
    background-color: #599996;
    color: #fff;
    border-bottom: 0 solid transparent;
    }
    
    
    /*Secondary colour: Blush, #F1C6D2, for secondary areas such as a sidebar or panels*/
 
    /*Sidebar background */
    
    .skin-blue .left-side,
    .skin-blue .main-sidebar,
    .skin-blue .wrapper {
    background-color: #F8DEE6;       /* Lighter Blush to pass the WCAG 2.2 level AA test */
    }


    /*Main body: Cream background, #FFF8EE, with headings in Nursery Teal*/
    
    .content-wrapper, .right-side
    {background-color: #FFF9F2;}
    
    
    /* Headings on Cream background: Nursery Teal */

    .content-wrapper h1,
    .content-wrapper h2,
    .content-wrapper h3,
    .content-wrapper h4,
    .content-wrapper h5,
    .content-wrapper h6 {
        color: #2F7F7B;
    }

    /* Panel headings on Blush background: Nursery Teal */

    .box-header .box-title,
    .box-header>.fa,
    .box-header>.glyphicon,
    .box-header>.ion {
        color: #2F7F7B;
    }
    
    
    /*Buttons: Sushine, #F2B705 */
  
    .btn,
    .btn-default,
    .btn:hover,
    .btn-default:hover {
    background-color: #FFFAE8;
               color: #2F7F7B;            /* text button colour */
               border-color: #2F7F7B;
    }

    
    /*Text: only white or Nursery Teal.*/    
    
    .skin-blue .main-sidebar label,       /* Normal text */
    .sidebar,
    body {
    color: #2F7F7B;                       /* Nursery Teal*/
    }

    /* Sidebar labels: large bold text for WCAG 2.2 AA */

    .skin-blue .main-sidebar label {
        font-size: 19px;
        font-weight: 700;
    }

    /* Checkbox colour: Nursery Teal */

    input[type='checkbox'] {
    -webkit-appearance: none;
    appearance: none;
    width: 14px;
    height: 14px;
    border: 1px solid #2F7F7B;
    border-radius: 3px;
    background-color: white;
    cursor: pointer;
    }

    /* Selected checkbox */

    input[type='checkbox']:checked {
        appearance: auto;
        accent-color: #2F7F7B;
     }

    /* Keyboard focus */

     input[type='checkbox']:focus-visible {
        outline: 2px solid #194844;
        outline-offset: 2px;
     }

    /* Additional styling */
  
    /* Browse button and filename field borders */

       .btn-file,
       .form-control[readonly] {
           padding-left: 6px;
           padding-right: 6px;
           border: 1px solid #2F7F7B;}
    

    /* File upload placeholder text colour */

    /* Filename field before uploading a CSV */

      .form-control[readonly]:placeholder-shown {
          background-color: #EEEEEE;}

      /* File upload placeholder text colour */

      .form-control[readonly]::placeholder {
          color: #595959;
          opacity: 1;}

    /* Filename field after selecting a CSV */

    .form-control[readonly]:not(:placeholder-shown) {
        background-color: #FFFFFF;
        color: #2F7F7B;}

    /* Browse button: hover effect */

      .btn-file:hover {
          background-color: #FFFCF2;}

    /* Browse button: pressed effect */

      .btn.btn-file:active,
      .btn.btn-file:active:hover,
      .btn.btn-file:active:focus {
          background-color: #FFFAE8;}

    /* Maintain consistent colours across button states */

      .btn-file:hover,
      .btn.btn-file:active,
      .btn.btn-file:active:hover,
      .btn.btn-file:active:focus {
          border-color: #2F7F7B;
          color: #2F7F7B;}
    
    /* Set the file upload progress bar colour to Nursery Teal */

      .shiny-file-input-progress .progress-bar {
          background-color: #2F7F7B;
          color: white;}
    
    /* Boxes border coloured */
   
       .box {
       border: 1px solid #2F7F7B;
       border-top: 3px solid #2F7F7B;}
    
       .box-body {                                  /* Text inside the white panels */
       color: #2F7F7B;
       }
 
   /* Set the border colour of boxes */
    
    .form-control,                                /* set the border colour of inputs fields */
    .selectize-control .selectize-input,          /* set the border colour of dropdown menus */
    .selectize-control .selectize-dropdown, 
    .selectize-control .selectize-input input {
    border-color: #2F7F7B;
    color: #2F7F7B;                               /* Text colour: Nursery Teal */
    }
    
    
    /* Numeric input arrows: Nursery Teal */

    input[type='number']::-webkit-inner-spin-button {
    -webkit-appearance: none;
    opacity: 1;
    background: transparent url('data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 12 20%22%3E%3Cpath fill=%22%232F7F7B%22 d=%22M1 8 L6 2 L11 8 Z M1 12 L6 18 L11 12 Z%22/%3E%3C/svg%3E') no-repeat center;
    width: 12px;
    height: 20px;
    cursor: pointer;
    }
    
    
    /* Dropdown menu: highlighted option */

    .selectize-dropdown .active,
    .selectize-dropdown .selected,
    .selectize-dropdown [data-selectable]:hover {
        background-color: #2F7F7B !important;
        color: #FFFFFF !important;
    }
    
    /* Dropdown menu: focus border and shadow */

    .selectize-control .selectize-input.focus {
        border-color: #2F7F7B !important;
        box-shadow: 0 0 5px #2F7F7B !important;
    }
    
    
    /* Dropdown arrow: Nursery Teal */

       .selectize-control.single .selectize-input::after {
           border-color: #2F7F7B transparent transparent transparent !important;
     }

    /* Dropdown arrow when the menu is open */

       .selectize-control.single .selectize-input.dropdown-active::after {
           border-color: transparent transparent #2F7F7B transparent !important;
     }


    /* Dropdown scrollbar width */

      .selectize-dropdown-content::-webkit-scrollbar {
          width: 8px;
     }

    /* Dropdown scrollbar background */

      .selectize-dropdown-content::-webkit-scrollbar-track {
          background-color: #FFFFFF;
     }

    /* Dropdown scrollbar thumb: Nursery Teal */

      .selectize-dropdown-content::-webkit-scrollbar-thumb {
         background-color: #2F7F7B;
         border-radius: 4px;
     }

    /* Dropdown scrollbar arrows: Nursery Teal */

      .selectize-dropdown-content::-webkit-scrollbar-button:vertical:decrement {
         background: white url('data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 12 12%22%3E%3Cpath fill=%22%232F7F7B%22 d=%22M1 9 L6 3 L11 9 Z%22/%3E%3C/svg%3E') no-repeat center;
         height: 10px;
      }

      .selectize-dropdown-content::-webkit-scrollbar-button:vertical:increment {
         background: white url('data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 12 12%22%3E%3Cpath fill=%22%232F7F7B%22 d=%22M1 3 L6 9 L11 3 Z%22/%3E%3C/svg%3E') no-repeat center;
         height: 10px;
      }
    
    .input-daterange .form-control,               /* changes the color of data range boxes */
    .input-daterange .input-group-addon,
    .datepicker-dropdown {
    border-color: #2F7F7B;
    }


   /* Font size of the reporting period dates */

      .input-daterange .form-control {
        font-size: 16px;
    }

    /* Adjust date range padding and font size of 'to' */

      .input-daterange .input-group-addon {
         padding-left: 5px;
         padding-right: 5px;
         font-size: 16px;
      }

    /* Align the date range separator */

       .input-daterange .input-group-addon {
          font-size: 16px;
          padding: 0 5px;
          line-height: 1;
          vertical-align: middle;
          background-color: #FFFFFF;
          color: #2F7F7B;
       }

   /* Adjust date range padding to display full dates */

   .input-daterange .input-group-addon {
    padding-left: 5px;
    padding-right: 5px;}

   /* Changes the background and text colours of the value boxes (results) */
   
     .small-box.bg-teal { background-color: #F8DEE6 !important;
                          color: #2F7F7B !important;
                          border: 1px solid #2F7F7B;
                        }

   /* KPI subtitles: large bold text for WCAG 2.2 AA */

     .small-box.bg-teal p {
        font-size: 19px;
        font-weight: 700;
     }


   /* Secondary colour: Blush for panel headers */
     .box-header { background-color: #F8DEE6; }        /* light Blush */


   /* Panel titles: large bold text for WCAG 2.2 AA */

      .box-header .box-title {
        font-size: 20px;
        font-weight: 700;
        color: #2F7F7B;
       }

   /* Align sidebar validation messages with input labels */

     .sidebar .shiny-output-error {
        padding-left: 14px;
        padding-right: 14px;
        font-size: 19px;
        font-weight: 700;
        color: #2F7F7B;
     }

   /* Style disabled sidebar inputs */

     .sidebar fieldset:disabled .form-control,
     .sidebar fieldset:disabled .input-group-addon {
         background-color: #E5E5E5;
         color: #595959;                                  /* greyed-out for product select and date range input */
         border-color: #AAAAAA;
         cursor: not-allowed;
}


"))),
    
    
    # Identify the main content for assistive technologies
    
    tags$main(
      
    
    # Empty-state design following industry UX best practices.
    #
    # Reference: Kaplan, K. (2021). Designing Empty States in Complex Applications: 3 Guidelines.
    # Nielsen Norman Group.
    # https://www.nngroup.com/articles/empty-state-interface-design/
    #
    # Purpose: communicate system status, provide learning cues and guide the analyst towards
    # the next action.
       
    #Adds a title in the body section
    h1("Residue Explorer"),
    
    
    # Display the welcome panel before a CSV file is uploaded
    
    conditionalPanel(
      condition = "!output.file_uploaded",
      
      fluidRow(
        box(
          h2("Getting started", class = "welcome-title"),
          width = 12,
          
          tags$div(
            style = "text-align: center;
                     padding: 40px;
                     color: #2F7F7B;
                     font-size: 18px;",
            
            tags$i(
              class = "fas fa-file-arrow-up fa-3x",             #Accessibility: hide pure decorative icons from screen readers 
              "aria-hidden" = "true"                            # the accompanying text already communicates the necessary information.
            ),                                                  # WCAG 2.2 - 1.1.1 Non-text Content
            
            h3("Start your residue analysis"),
            
            p("Upload a CSV file using the sidebar to begin."),
            
            p("Your plots, statistics and investigation results
                   will appear here."),
            
            tags$hr(),
            
            p("1. Upload a CSV file"),
            p("2. Select the product and reporting period"),
            p("3. Explore the results")
          )
        )
      )
    ),
    
    
    # Display analytical results only after uploading a CSV
    
    conditionalPanel(
      condition = "output.file_uploaded",
      
      h2("Analysis results"),
      
      p("Summary indicators use retained results only.",
        style = "color: #2F7F7B;"),      
    
    
      # Two dynamic value boxes, each occupying 6 of the 12 columns.
    fluidRow(                                                                   #Creates a horizontal row in the dashboard body
      valueBoxOutput("zero_count", width = 6),                                  #Week 2 - Section 2.10 Customising the Body - Boxes 
      valueBoxOutput("ad_result", width = 6)
    ),
    
    
    textOutput("ad_message"),
    
    
    # A full-width box for the main interactive plot.                           
    fluidRow(
      box(title = "Results over time",
          width = 12,
          p("Red triangles require investigation; green circles do not. Dashed and dotted lines show the run and single-result thresholds."),
          p("Click a point to see its date and original data row, excluding the CSV header.
             Use the plot toolbar to save a PNG."),
          girafeOutput("time_plot") %>%
            withSpinner(
              type = 4,
              color = "#2F7F7B",
              size = 0.5,
              caption = "Loading residue results..."
            ))
    ),
    
    
    fluidRow(
      box(title = "Selected results", width = 12,
          uiOutput("inspect_ui"),
          tableOutput("selected_table"))
    ),
    
    
    fluidRow(
      box(title = "Review flagged results", width = 12,
          p("Tick a result to exclude it from the plots and statistics. Untick it to restore it."),
          p("Flags are based on the original results in the selected period, before exclusions."),
          tableOutput("flagged_table"),                          #creates a placeholder where a table will be displayed
          uiOutput("exclude_ui"))                                #creates a placeholder for a dynamic UI element generated by the server
    ),
    
    
    fluidRow(
      box(title = "Density of positive results", width = 12,
          p("Only positive retained results are included. Save a PNG using the plot toolbar."),
          girafeOutput("density_plot") %>%
            withSpinner(
              type = 4,
              color = "#2F7F7B",
              size = 0.5,
              caption = "Calculating density..."))
    ) #closes fluidRow
   )  #closes conditionalPanel
  )   #closes tags$main
 )    #closes dashboardBody
)     #closes dashboardPage


# ============================================================
# 2. SERVER - calculations and reactive outputs
# ============================================================

server <- function(input, output, session) {
  
  
  # Check whether a CSV file has been uploaded
  
  output$file_uploaded <- reactive({
    !is.null(input$file)
  })
  
  outputOptions(output, "file_uploaded",
                suspendWhenHidden = FALSE)
 
  
 ##STEP 1. Read the file whenever the analyst uploads a CSV.
    
  #Read the file whenever the analyst uploads a CSV             
  uploaded_data <- reactive({                                   #reactive() defines a reusable calculation or data transformation
   
     validate(need(!is.null(input$file),                        #validate () [Week 4 - Section 4.2 - Validate]
                  message = "Please upload a CSV file."))       #!is.null() standard R function that checks whether an object is not NULL 
                                                                #need() is a Shiny function that evaluates a condition and returns
                                                                #a message if that condition is not satisfied
     #Read the uploaded file
     data_toys <- read.csv(input$file$datapath,
                           check.names = FALSE)                 #check.names is an argument that might modify the column names to be valid to R
                                                                #(see ?read.csv)
  
     #validate the number of columns and its data 
     validate(need(ncol(data_toys) >= 2 && nrow(data_toys) > 0,
                   message = "The CSV must contain dates and at least one product."))
    
     #validate duplicated columns (same product reported twice)
     validate(need(!anyDuplicated(names(data_toys)),
                   message = "Column names must be unique."))
  
     #The first column contains dates; the remaining columns are products
     data_toys[, 1] <- as.Date(data_toys[, 1],
                               format = "%Y-%m-%d")
  
     #The first column contains any missing values
     validate(need(!anyNA(data_toys[, 1]),
                   message = "Dates must use YYYY-MM-DD format."))
     data_toys
  })
  
  
 ##STEP 2. Create the product and date inputs from the file CSV
  
  #Create the product input from the file uploaded to show in the      #Week 1 - section 1.7 Render functions - Complex outputs - UI renderUI
  #drop-down menu input in the UI
  output$product_ui <- renderUI({                                      #assigns the generated content to an output called "product_ui"
    validate(need(!is.null(input$file),                                #validate() can be placed at the beginning of any reactive()
                  message = "Upload a CSV file to select a product"))  #or render*() function () (Week 4 - section 4.2 - Validate)
    
    data_toys <- uploaded_data()                                       #uploaded_data() is a reactive expression that retrieves the dataset and assigns it to a local object called "data"
    selectInput(inputId = "product",
                label = "Select product",
                choices = names(data_toys)[-1])                        #all columns except the first (date) are product names
  })

  
  #Create the date input from the file uploaded
  output$dates_ui <- renderUI({
    validate(need(!is.null(input$file),                                #validate() can be placed at the beginning of any reactive()
                  message = "Upload a CSV file to select a date"))     #or render*() function () (Week 4 - section 4.2 - Validate)
    
    data_toys <- uploaded_data()
        dateRangeInput(inputId = "dates",
                       label = "Reporting period",
                       start = min(data_toys[[1]]),
                       end = max(data_toys[[1]]),
                       min = min(data_toys[[1]]),
                       max = max(data_toys[[1]]))
  })
  
  
 ##STEP 3. Select the product and keep its original row number
  
  #Select the product and keep its original row number
  product_data <- reactive({
    data_toys <- uploaded_data()
    validate(need(length(input$product) == 1 &&
                    input$product %in% names(data_toys)[-1],
                  message = "Select a product"),
             need(length(input$dates) == 2 &&
                    !anyNA(input$dates) == TRUE,                       #Confirm there are no missing values
                  message = "Select a date range"))

  
  #Select the column whose name is stored in input$product
  values <- data_toys[, input$product]                                 #returns all rows of the selected column in products
  
  
  #Validate the values stored in the selected product column
  validate(need(is.numeric(values) |                                   #validates if the obs of the selected product are numeric OR
                  all(is.na(values)),                                  #all the values in the column are missing values
                message = "Product results must be numbers or blank cells"))
  
  
  #Converts the object values into a numeric vector (bcs must be \u00B5g per part)
  values <- as.numeric(values)
  
  
  #Validates if missing or a finite and non-negative whole number
  validate(need(all(is.na(values) |
                      (is.finite(values) &
                         values >= 0 &
                         values == floor(values))),
                message = "Residue must be a nonnegative whole number"))     #message if validation in need() is not verified
  

  #Create a dataset to transform the original dataset containing multiple
  #products into a smaller dataset containing only the information
  #relevant to the selected product (column1 = vector1, Column2 = vector2)
  results <- data.frame(Row = 1:nrow(data_toys),                       #assigns an original data row number to every observation
                        Date = data_toys[, 1],                         #stores the 1st column (date) of the dataset
                        Residue = values)                              #values already contains the obs of the selected product

  
  #NA means the product was not made on that day, not a zero residue.
  results <- results %>%                                               #using pipes %>% to pass the results of one operation to the next operation
    
    #removes days when the product was not manufactured
    filter(!is.na(Residue)) %>%                                        #filters/retains non-missing values
    
    #retains obs within the selected period
    filter(Date >= input$dates[1], Date <= input$dates[2]) %>%         #retains only obs within the selected period by the analyst
    
    #sort observations by date and original row number
    arrange(Date, Row)                                                 #sorts the dataset in ascending order
  

  #final validation to check filtered dataset is not empty             #prevent statistical calculations from being performed on
  validate(need(nrow(results) > 0,                                     #an empty dataset
                message = "No results in this date range."))
  results
  })



 ##STEP 4. Create a dataset containing the product obs that require investigation

 flagged_data <- reactive({
   data_toys <- product_data()
   validate(need(isTRUE(input$run_threshold >= 0),
                 message = "Enter a valid run threshold"),
            need(isTRUE(input$single_threshold >= 0),
                 message = "Enter a valid single threshold"),
            need(isTRUE(input$run_length >= 1 &&                            #&& requires both conditions to be satisfied, evaluates second condition only if necessary
                        input$run_length == floor(input$run_length)),       #minimum consecutive results
                 message = "Run length must be a positive whole number")
            ) 

   
   #The supplied function returns TRUE or FALSE for every result
   data_toys$Flag <- flag_points(data_toys$Residue,                         #creates a new column "Flag" in the data_toys dataset
                                 run_threshold = input$run_threshold,       #and assigns the results returned by flag_point() function
                                 run_length = input$run_length,             #data_toys$Residue was created above in Results data frame
                                 single_threshold = input$single_threshold) 
   

   #Convert TRUE/FALSE into descriptive labels for the plot and tables.
   data_toys$Status <- ifelse(data_toys$Flag,                               #adds the column "Status" to the dataset
                         "Investigate",                                     #value if condition is TRUE
                         "Within rules")                                    #value if condition is FALSE
   
   data_toys$Label <- paste("Row",                                          #adds the column "Label" to the dataset
                            data_toys$Row,
                            "|",
                            data_toys$Date,
                            "|",
                            data_toys$Residue, "\u00B5g")
   data_toys  
   
   })


 ##STEP 5. Give analysts a choice to remove each flagged observation
 output$exclude_ui <- renderUI({
   data_toys <- flagged_data() %>% filter(Flag)
                if (nrow(data_toys) == 0) {
                return(p("No observations require investigation"))
   }

   #Create checkboxes to allow the analyst to exclude flagged results       #Week 1 - Section 1.8 - checboxGroupInput
   checkboxGroupInput(inputId = "exclude",
                      label = "Exclude flagged results",
                      choiceNames = data_toys$Label,                        #choiceNames -> what the user sees to choose from
                      choiceValues = data_toys$Row)                         #choiceValues -> what the server receives as corresponding input
})

 
 ##STEP 6. Create the retained data used by all report outputs
 retained_data <- reactive({
   
   #retrieve data
   data_toys <- flagged_data()
   
   #Exclude only flagged observations selected by the analyst
   data_toys <- data_toys %>%
     filter((Flag == TRUE & Row %in% input$exclude) == FALSE)
   
   data_toys
 })
 
 
 
 ##STEP 7. Create the interactive time plot (Week 5).
 output$time_plot <- renderGirafe({                           #Girafe turns a plot into an interactive plot
   
   #retrieve the dataset
   data_toys <- retained_data()
   
   #validate the dataset
   validate(need(nrow(data_toys) > 0,
                 message = "All results have been excluded"))
   
   #render the plot
   plot <- ggplot(data_toys,
                  aes(x = Date, y = Residue)) +               #at this stage it is defined the axes but no obs. or graphical elements
     
     #add a horizontal reference line to the plot
     geom_hline(yintercept = input$run_threshold,             #reference line depends on the analyst input
                linetype = "dashed",                               
                colour = "#194844") +
     
     #add a horizontal reference line to the plot
     geom_hline(yintercept = input$single_threshold,
                linetype = "dotted",
                colour = "#194844") +
     
     #add the interactive observations
     geom_point_interactive(aes(colour = Status,              #adds the interactive part to geom_point() by the ggiraph package
                                shape = Status,               # and creates a point for every observation in the dataset
                                data_id = Row,                #data_id = Row associates every plotted obs with its original row number
                                                              # data_id is the connection btw the interactive plot and the data
                                tooltip = Label),             #tooltip = Label displays descriptive information when hovering over a point
                            size = 3) +                       #size outside aes(), every obs, has the same fixed size
     
     #define the colours manually                                #without scale_colour_manual() ggplot automatically choose the colours
     scale_colour_manual(values = c("Investigate" = "#B2182B",
                                    "Within rules" = "#237A3B")) +
     
     #define the shapes manually
     scale_shape_manual(values = c("Investigate" = 17,        #shape 17: triangle, shape 16: circle
                                   "Within rules" = 16)) +
     
          #Show all months on the x-axis
     scale_x_date(date_breaks = "1 month",
                  date_labels = "%b %Y") +
     
          #Apply a predefined graphical theme, remove the grey background and grid lines associated
     #with the default ggplot theme
     theme_classic() +
     
     #Introduce further customisation
     theme(text = element_text(colour = "#2F7F7B"),           #text: controls the general text appearance
           axis.text = element_text(colour = "#2F7F7B"),      #axis.text: controls the text of the axis tick labels
           axis.title.x = element_text(margin = margin(t = 10)),
           axis.title.y = element_text(margin = margin(r = 11))) +
     
     #Define the graphical labels
     labs(title = paste("Residue over time -", input$product),
          x = "Date",
          y = "Residue (\u00B5g per part)",
          colour = "Result",                                  #sets the colour legend title
          shape = "Result")                                   #sets the shape legend title
   
   
   #Convert the plot into an interactive plot
   girafe(ggobj = plot,                                       #ggplot: the ggplot object to convert
          width_svg = 9,                                      #define the SVG (image format) plot width in inches
          height_svg = 3,                                     #define the SVG (image format) plot height in inches
                         #selection options
          options = list(opts_selection(type = "single",         #allows the analyst to select a point/observation at a time */
                                        css = "stroke:#194844;   /* colour of the selected point's outline */
                                        stroke-width:2.5px;"),     #thickness of the outline
                         #hover options
                         opts_hover(css = "cursor:pointer;       #changes the cursor to a pointing hand
                                    stroke:#2F7F7B;              /*changes the outline colour*/
                                    stroke-width:1px;"),         #increases the outline thickness
                         
                         #tooltip options -> defines the appearance of the small information box displayed when hovering over an obs.
                         opts_tooltip(css = "background:white;
                                      color:#2F7F7B;
                                      border:1px solid #2F7F7B;"),
                         
                         #enables the toolbar functionality that allows the analyst to save the plot as a PNG image
                         opts_toolbar(saveaspng = TRUE,
                                      fixed = TRUE,
                                      icon_color = "#2F7F7B")))
 })
 
 
 #STEP 8. Offer a keyboard-accessible alternative to clicking a point.
 #        Creates a drop-down menu that allows the selection of an individual obs.
 output$inspect_ui <- renderUI({                                  #renderUI() function generates UI elements dynamically from the server
                                                                  #use renderUI() rather than selectInput() directly in the UI bcs
                                                                  # available choices depend on the retained obs which may change whenever
                                                                  # the analyst excludes an observation
   #retrieve the dataset
   data_toys <- retained_data()
   
   #create a vector containing the row numbers
   choices <- as.character(data_toys$Row)
   
   #assign descriptive names to each row number
   names(choices) <- data_toys$Label
   
   #create the drop-down menu
   selectInput(inputId = "inspect",
               label = "Or select a result by row and date",
               choices = c("Choose a result" = "none", choices),
               selected = "none")
 })   
   
   #Display the rows chosen in the plot or in the ordinary input
   output$selected_table <- renderTable({                         #generates a table dynamically in the server and sends to the placeholder in the UI
     
     #retrieve the dataset
     data_toys <- retained_data()                                 #retrieves the dataset containing the obs not excluded
     
     #creates an object with the rows selected
     selected <- c(input$time_plot_selected,                      #selects the row clicked in the plot and row selected from
                   input$inspect)                                 # from the drop-down menu and combines these two values c()
     
     #filters the data selected                                   #Note: if same row selected in click plot and drop-down menu
     data_toys %>%                                                # filter only picks one row, does not repeat bcs it does not
       filter(Row %in% selected) %>%                              # care how many times it exists
         select(Row, Date, Residue, Status) %>%
           mutate(Date = as.character(Date))                      #converts date into a string to ensure is displayed as readable text
   })
   
   
   #Display all obs originally flagged for investigation and
   #indicate if the analyst decided to exclude or retain each obs
   output$flagged_table <- renderTable({
     
     #retrieve the dataset and filters data
     data_toys <- flagged_data() %>%
                    filter(Flag == TRUE)                          #retains only obs which flag is TRUE
     
     #then create a new column called "Decision"
     data_toys$Decision <- ifelse(data_toys$Row %in% input$exclude,
                                  "Excluded", "Retained")
     
     #then select the columns to display
     data_toys %>%
        select(Row, Date, Residue, Decision) %>%
          mutate(Date = as.character(Date))                       #converts date into a string to ensure is displayed as readable text
   })
   
   
 ##STEP 9. Count observations with exactly zero residue and 
 ##        display that number in a value box in the dashboard   
   output$zero_count <- renderValueBox({
     
     #retrieve the dataset
     data_toys <- retained_data()
     
     #define the content and appearance of the box
     valueBox(value = sum(data_toys$Residue == 0),
              subtitle = "Number of zero results",
              color = "teal")
   })
   
   
 ##STEP 10. Keep only obs with positive residue measurements
   
   #create a reactive dataset with obs not excluded by the analyst
   positive_data <- reactive({                                     #reactive() defines a reusable calculation or data transformation
     retained_data() %>% filter(Residue > 0)                       # set of instructions that Shiny remembers and executes whenever
   })                                                              # its result is needed and its dependencies have changed
   
   
 ##STEP 11. Apply the supplied Anderson-Darling function.
 # The test requires at least 8 values and variation in those values.
 # Return NA when it cannot be calculated, rather than showing a false p-value.
 ad_result <- reactive({                                                     #reusable expression
   
   #retrieve the data set
   data_toys <- positive_data()
   
   #check two conditions before performing the AD test
   if (nrow(data_toys) < 8 || length(unique(data_toys$Residue)) < 2) {       #test requires at least 8 observations and
     return(NA_real_)                                                        # at least 2 distinct values
   }                                                                         #if one of the conditions fails, test is not performed
   ad_pvalue(data_toys$Residue)
 })
 
 
 #Display the p-value of the AD normality test in a value box, shows N/A
 # whenever the test cannot be performed
  output$ad_result <- renderValueBox({                                       #generates a dynamic value box
   
   #retrieve the value of the previous defined reactive expression
   value <- ad_result()
   
      value <- ifelse(is.na(value), "N/A", signif(value, 4))                 #rounds the number to 4 digits
   
   #create the value box
   valueBox(value = value,
            subtitle = "Anderson-Darling p-value",
            color = "teal")
 })
 
 
 #Display message whenever the AD test cannot be performed
  output$ad_message <- renderText({                                          #generates the dynamic text output
   
   #retrieve the dataset
   data_toys <- positive_data()
   
   #check the number of observations
   if (nrow(data_toys) < 8) {
     "AD test: at least 8 positive results are needed."
   } else if (length(unique(data_toys$Residue)) < 2) {
     "AD test: positive results must vary."
   } else {
     ""
   }
   
 })
 
 ##STEP 12. Plot the density of positive retained results.
 output$density_plot <- renderGirafe({
   
   #Retrieve the dataset
   data_toys <- positive_data()
   
   
   validate(need(nrow(data_toys) >= 2,
                 message = "At least 2 positive results are needed for a density plot."),
            need(length(unique(data_toys$Residue)) > 1,
                 message = "Positive results must vary for this density plot.")
   )
   
   #Density plot
   plot <- ggplot(data_toys, aes(x = Residue)) +
     geom_density(fill = "#E8A0B4", colour = "#2F7F7B") +
     theme_classic() +
     theme(text = element_text(colour = "#2F7F7B"),
           axis.text = element_text(colour = "#2F7F7B"),
           axis.title.x = element_text(margin = margin(t = 10)),
           axis.title.y = element_text(margin = margin(r = 10))) +
     labs(title = paste("Density of positive results -", input$product),
          x = "Residue (\u00B5g per part)",
          y = "Density")
   
   
   density_points <- ggplot_build(plot)$data[[1]]
   
   # Create interactive tooltips
   density_points$Label <- paste(
     "Residue:", round(density_points$x, 2),
     "| Density:", round(density_points$y, 5)
   )
   
   # Add interactive points along the density curve
   plot <- plot +
     geom_point_interactive(
       data = density_points,
       aes(x = x,
           y = y,
           tooltip = Label,
           data_id = x),
       inherit.aes = FALSE,
       colour = "#2F7F7B",
       size = 2,
       alpha = 0.01
     )
   
   
   # A girafe object also provides the PNG toolbar for this plot.
   girafe(ggobj = plot,
          width_svg = 9,
          height_svg = 3,
          options = list(
            
            # Hover effect
            opts_hover(css = "cursor:pointer;
                           opacity:1;
                           fill:#2F7F7B;
                           stroke:#2F7F7B;"),
            
            # Selection effect
            opts_selection(type = "single",
                           css = "opacity:1;
                               fill:#2F7F7B;
                               stroke:#2F7F7B;"),
            
            # Tooltip appearance
            opts_tooltip(css = "background:white;
                             color:#2F7F7B;
                             border:1px solid #2F7F7B;"),
            
            # Toolbar
            opts_toolbar(saveaspng = TRUE,
                         fixed = TRUE,
                         icon_color = "#2F7F7B")
          ))
 })
}

# ============================================================
# 3. RUN THE APP
# ============================================================
shinyApp(ui, server)

