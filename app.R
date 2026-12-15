library(shiny)
library(reticulate)
library(keras3)
library(shinyjs)

model_path <- "models/cnn_best.keras"
metrics_path <- "results/metrics/model_comparison.csv"
gradcam_path <- "results/plots/gradcam_target_spot.png"

class_names <- c(
  "Bacterial Spot",
  "Early Blight",
  "Late Blight",
  "Leaf Mold",
  "Septoria Leaf Spot",
  "Spider Mites",
  "Target Spot",
  "Yellow Leaf Curl Virus",
  "Tomato Mosaic Virus",
  "Healthy"
)

ui <- fluidPage(
  
  useShinyjs(),
  
  tags$head(
    
    tags$style(HTML("

      body {
        background-color: #f3f7f2;
        font-family: Arial, sans-serif;
        color: #26352a;
      }

      .main-header {
        background: #216b3a;
        color: white;
        padding: 25px 15px;
        text-align: center;
        border-radius: 12px;
        margin-top: 20px;
        margin-bottom: 20px;
      }

      .main-header h1 {
        font-size: 32px;
        font-weight: bold;
        margin: 5px;
      }

      .main-header p {
        font-size: 16px;
        margin-top: 8px;
        color: #edf7ee;
      }

      .panel-box {
        background: white;
        padding: 22px;
        border-radius: 14px;
        margin-bottom: 22px;
        box-shadow: 0 3px 12px rgba(0,0,0,0.07);
        border: 1px solid #e5ece5;
        overflow: hidden;
      }

      .section-title {
        color: #216b3a;
        font-size: 21px;
        font-weight: bold;
        margin-top: 0;
        margin-bottom: 18px;
        padding-bottom: 12px;
        border-bottom: 2px solid #e5eee7;
      }

      .description {
        color: #66736a;
        font-size: 14px;
        line-height: 1.8;
      }

      .prediction-card {
        background: #edf7ef;
        border-left: 5px solid #278747;
        padding: 18px;
        border-radius: 9px;
        margin-top: 10px;
        overflow-wrap: anywhere;
      }

      .prediction-text {
        font-size: 21px;
        font-weight: bold;
        color: #216b3a;
        line-height: 1.6;
      }

      .confidence-text {
        font-size: 18px;
        color: #278747;
        font-weight: bold;
      }

      .placeholder-text {
        color: #89958c;
        text-align: center;
        padding: 35px 10px;
        font-size: 15px;
        line-height: 1.8;
      }

      .image-area img {
        max-width: 100%;
        max-height: 300px;
        width: auto;
        height: auto;
        display: block;
        margin: auto;
        object-fit: contain;
        border-radius: 10px;
      }

      .btn-danger {
        background-color: #c94444;
        border-color: #c94444;
        font-weight: bold;
        padding: 10px;
        border-radius: 8px;
        margin-top: 10px;
      }

      .btn-danger:hover {
        background-color: #a52f2f;
      }

      .btn-success {
        background-color: #216b3a;
        border-color: #216b3a;
        font-weight: bold;
        border-radius: 8px;
      }

      table {
        width: 100% !important;
        table-layout: auto;
      }

      th {
        background-color: #216b3a;
        color: white;
        padding: 11px !important;
        text-align: center;
      }

      td {
        padding: 10px !important;
        text-align: center;
        overflow-wrap: anywhere;
      }

      .footer-text {
        text-align: center;
        color: #778579;
        padding: 15px;
        font-size: 13px;
      }

      @media (max-width: 768px) {

        .main-header h1 {
          font-size: 25px;
        }

        .panel-box {
          padding: 15px;
        }

      }

    ")),
    
    tags$script(HTML("
      Shiny.addCustomMessageHandler(
        'clearFileInput',
        function(message) {

          var element = document.getElementById(message.id);

          if (element) {
            element.value = '';
          }

        }
      );
    "))
  ),
 
  div(
    class = "main-header",
    
    h1("AgriVision AI"),
    
    p("Tomato Disease Detection System")
  ),
  

  fluidRow(
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "Upload Image 1",
          class = "section-title"
        ),
        
        p(
          "Upload the first tomato leaf image.",
          class = "description"
        ),
        
        fileInput(
          "image1",
          "Choose First Image",
          accept = c(".png", ".jpg", ".jpeg")
        ),
        
        actionButton(
          "clear_image1",
          "Clear Image 1",
          icon = icon("trash"),
          class = "btn-danger",
          width = "100%"
        )
      )
    ),
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "Upload Image 2",
          class = "section-title"
        ),
        
        p(
          "Upload another image to compare its prediction.",
          class = "description"
        ),
        
        fileInput(
          "image2",
          "Choose Second Image",
          accept = c(".png", ".jpg", ".jpeg")
        ),
        
        actionButton(
          "clear_image2",
          "Clear Image 2",
          icon = icon("trash"),
          class = "btn-danger",
          width = "100%"
        )
      )
    )
  ),
  
  fluidRow(
    
    column(
      width = 12,
      
      actionButton(
        "clear_both",
        "Clear Both Images",
        icon = icon("trash"),
        class = "btn-danger",
        width = "100%"
      )
    )
  ),
  
  br(),
  
 
  fluidRow(
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "First Uploaded Image",
          class = "section-title"
        ),
        
        div(
          class = "image-area",
          
          uiOutput("image_display1")
        )
      )
    ),
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "Second Uploaded Image",
          class = "section-title"
        ),
        
        div(
          class = "image-area",
          
          uiOutput("image_display2")
        )
      )
    )
  ),
 
  fluidRow(
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "Image 1 Prediction",
          class = "section-title"
        ),
        
        uiOutput("prediction1"),
        
        h4("All Class Probabilities"),
        
        tableOutput("probabilities1")
      )
    ),
    
    column(
      width = 6,
      
      div(
        class = "panel-box",
        
        h3(
          "Image 2 Prediction",
          class = "section-title"
        ),
        
        uiOutput("prediction2"),
        
        h4("All Class Probabilities"),
        
        tableOutput("probabilities2")
      )
    )
  ),
  
 
  div(
    class = "panel-box",
    
    h3(
      "Model Comparison",
      class = "section-title"
    ),
    
    p(
      "Performance comparison between CNN and MobileNetV2.",
      class = "description"
    ),
    
    tableOutput("comparison")
  ),
  
 
  div(
    class = "panel-box",
    
    h3(
      "Grad-CAM Visualization",
      class = "section-title"
    ),
    
    p(
      "Visual explanation of the image regions highlighted by the saved Grad-CAM result.",
      class = "description"
    ),
    
    imageOutput(
      "gradcam",
      height = "350px"
    )
  ),
 
  div(
    class = "panel-box",
    
    h3(
      "About AgriVision AI",
      class = "section-title"
    ),
    
    p(
      "AgriVision AI uses a Convolutional Neural Network (CNN) to classify tomato leaf diseases from uploaded images. It also allows users to compare predictions from two different tomato leaf images.",
      class = "description"
    )
  ),
  
  div(
    class = "footer-text",
    "AgriVision AI | Tomato Disease Detection"
  )
)


server <- function(input, output, session) {
  
  image1_data <- reactiveVal(NULL)
  
  image2_data <- reactiveVal(NULL)
  
 
  model <- tryCatch(
    
    {
      keras3::load_model(model_path)
    },
    
    error = function(e) {
      e
    }
  )
  
 
  observeEvent(
    input$image1,
    {
      image1_data(input$image1)
    },
    ignoreNULL = TRUE
  )
  

  observeEvent(
    input$image2,
    {
      image2_data(input$image2)
    },
    ignoreNULL = TRUE
  )
  
 
  observeEvent(
    input$clear_image1,
    {
      
      image1_data(NULL)
      
      session$sendCustomMessage(
        "clearFileInput",
        list(id = "image1")
      )
      
    }
  )
  
 
  observeEvent(
    input$clear_image2,  
    {
      
      image2_data(NULL)
      
      session$sendCustomMessage(
        "clearFileInput",
        list(id = "image2")
      )
      
    }
  )
  
 
  observeEvent(
    input$clear_both,
    {
      
      image1_data(NULL)
      
      image2_data(NULL)
      
      session$sendCustomMessage(
        "clearFileInput",
        list(id = "image1")
      )
      
      session$sendCustomMessage(
        "clearFileInput",
        list(id = "image2")
      )
      
    }
  )
  
 
  output$image_display1 <- renderUI({
    
    if (is.null(image1_data())) {
      
      return(
        div(
          class = "placeholder-text",
          
          icon(
            "image",
            style = "font-size:40px;"
          ),
          
          br(),
          
          "No first image uploaded"
        )
      )
    }
    
    imageOutput("uploaded_image1")
  })
  
  output$uploaded_image1 <- renderImage({
    
    uploaded <- image1_data()
    
    req(uploaded)
    
    list(
      src = uploaded$datapath,
      contentType = uploaded$type,
      alt = "First Tomato Leaf Image"
    )
    
  }, deleteFile = FALSE)
  
 
  output$image_display2 <- renderUI({
    
    if (is.null(image2_data())) {
      
      return(
        div(
          class = "placeholder-text",
          
          icon(
            "image",
            style = "font-size:40px;"
          ),
          
          br(),
          
          "No second image uploaded"
        )
      )
    }
    
    imageOutput("uploaded_image2")
  })
  
  output$uploaded_image2 <- renderImage({
    
    uploaded <- image2_data()
    
    req(uploaded)
    
    list(
      src = uploaded$datapath,
      contentType = uploaded$type,
      alt = "Second Tomato Leaf Image"
    )
    
  }, deleteFile = FALSE)

  predict_leaf <- function(image_path) {
    
    if (inherits(model, "error")) {
      stop(
        paste(
          "CNN model loading error:",
          conditionMessage(model)
        )
      )
    }
    
    img <- keras3::image_load(
      image_path,
      target_size = c(224, 224)
    )
    
    img_array <- keras3::image_to_array(img)
    
  
    img_array <- array_reshape(
      img_array,
      c(1, 224, 224, 3)
    )
    
    raw_predictions <- predict(
      model,
      img_array,
      verbose = 0
    )
    
    predictions <- as.numeric(raw_predictions)
    
    if (length(predictions) != length(class_names)) {
      stop("The model did not return exactly 10 class values.")
    }
    
    if (any(!is.finite(predictions))) {
      stop("The model returned invalid prediction values.")
    }
    
    if (any(predictions < 0) || any(predictions > 1) ||
        abs(sum(predictions) - 1) > 0.001) {
      stop(
        paste(
          "Unexpected model output.",
          "The output does not look like valid softmax probabilities."
        )
      )
    }
    
    predicted_index <- which.max(predictions)
    
    predicted_class <- class_names[predicted_index]
    
    confidence <- predictions[predicted_index] * 100
    
    probability_table <- data.frame(
      Disease = class_names,
      Probability = round(predictions * 100, 2)
    )
    
    probability_table <- probability_table[
      order(
        probability_table$Probability,
        decreasing = TRUE
      ),
    ]
    
    rownames(probability_table) <- NULL
    
    cat("\n\n")
    cat("CNN PREDICTION\n")
    cat("\n")
    
    print(probability_table)
    
    cat("\nProbability Sum:\n")
    print(sum(predictions))
    
    cat("\nMaximum Probability:\n")
    print(max(predictions))
    
    cat("\nConfidence Percentage:\n")
    print(confidence)
    
    cat("\n\n")
    
    list(
      disease = predicted_class,
      confidence = confidence,
      probabilities = probability_table
    )
  }
  
 
  prediction_result1 <- reactive({
    
    uploaded <- image1_data()
    
    req(uploaded)
    
    tryCatch(
      
      {
        predict_leaf(uploaded$datapath)
      },
      
      error = function(e) {
        
        list(
          error = conditionMessage(e)
        )
        
      }
    )
  })
  
  
  prediction_result2 <- reactive({
    
    uploaded <- image2_data()
    
    req(uploaded)
    
    tryCatch(
      
      {
        predict_leaf(uploaded$datapath)
      },
      
      error = function(e) {
        
        list(
          error = conditionMessage(e)
        )
        
      }
    )
  })
  
  output$prediction1 <- renderUI({
    
    if (is.null(image1_data())) {
      
      return(
        div(
          class = "placeholder-text",
          "Upload the first image to see its prediction."
        )
      )
    }
    
    result <- prediction_result1()
    
    if (!is.null(result$error)) {
      
      return(
        div(
          class = "prediction-card",
          style = "background:#fff0f0; border-color:#c94444;",
          
          h4("Prediction Error"),
          
          result$error
        )
      )
    }
    
    div(
      class = "prediction-card",
      
      h4("Detected Disease"),
      
      div(
        class = "prediction-text",
        result$disease
      ),
      
      br(),
      
      div(
        class = "confidence-text",
        
        paste0(
          "Confidence: ",
          sprintf("%.2f", result$confidence),
          "%"
        )
      )
    )
  })
  
  output$prediction2 <- renderUI({
    
    if (is.null(image2_data())) {
      
      return(
        div(
          class = "placeholder-text",
          "Upload the second image to see its prediction."
        )
      )
    }
    
    result <- prediction_result2()
    
    if (!is.null(result$error)) {
      
      return(
        div(
          class = "prediction-card",
          style = "background:#fff0f0; border-color:#c94444;",
          
          h4("Prediction Error"),
          
          result$error
        )
      )
    }
    
    div(
      class = "prediction-card",
      
      h4("Detected Disease"),
      
      div(
        class = "prediction-text",
        result$disease
      ),
      
      br(),
      
      div(
        class = "confidence-text",
        
        paste0(
          "Confidence: ",
          sprintf("%.2f", result$confidence),
          "%"
        )
      )
    )
  })
  
  output$probabilities1 <- renderTable({
    
    req(image1_data())
    
    result <- prediction_result1()
    
    validate(
      need(
        is.null(result$error),
        "Probabilities are unavailable."
      )
    )
    
    result$probabilities
    
  },
  striped = TRUE,
  bordered = TRUE,
  hover = TRUE
  )
  
  output$probabilities2 <- renderTable({
    
    req(image2_data())
    
    result <- prediction_result2()
    
    validate(
      need(
        is.null(result$error),
        "Probabilities are unavailable."
      )
    )
    
    result$probabilities
    
  },
  striped = TRUE,
  bordered = TRUE,
  hover = TRUE
  )
  
 
  output$comparison <- renderTable({
    
    validate(
      need(
        file.exists(metrics_path),
        "Model comparison file was not found."
      )
    )
    
    comparison <- read.csv(
      metrics_path,
      stringsAsFactors = FALSE
    )
    
    comparison
    
  },
  striped = TRUE,
  bordered = TRUE,
  hover = TRUE
  )
 
  output$gradcam <- renderImage({
    
    validate(
      need(
        file.exists(gradcam_path),
        "Grad-CAM image was not found."
      )
    )
    
    list(
      src = normalizePath(gradcam_path),
      contentType = "image/png",
      alt = "Grad-CAM Visualization"
    )
    
  }, deleteFile = FALSE)
  
}

shinyApp(
  ui = ui,
  server = server
)
