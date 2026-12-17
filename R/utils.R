pluck <- function(x, name) {
  x[[name]]
}


cli_abort_if_not <- function(
  ...,
  .call = .envir,
  .envir = parent.frame(),
  .frame = .envir
) {
  dots <- list(...)
  dots_names <- names(dots)
  for (i in seq_len(length(dots))) {
    if (!all(dots[[i]])) {
      cli::cli_abort(
        dots_names[i],
        .call = .call,
        .envir = .envir,
        .frame = .frame
      )
    }
  }
  invisible(NULL)
}

`%||%` <- function(x, y) {
  if (is.null(x)) y else x
}

#' Convert Markdown to HTML
#'
#' Use it to write question text in Markdown.
#'
#' @param text A character string containing Markdown text.
#' @return A character string of HTML.
#' @examples
#' md("Describe **your _answer_**.")
#' @export
md <- function(text) {
  commonmark::markdown_html(text)
}

#' Get the ID of the most recently created quiz or question
#'
#' `last_quiz_id()` gives the id of the quiz most recently created with [create_quiz()] in this R
#' session. If there isn't one, it asks 'Canvas' for the newest quiz in the course.
#' `last_question_id()` gives the id of the question most recently created with
#' [create_question()] in this R session.
#'
#' @return The id, or `NA` if there isn't one.
#' @examples
#' \dontrun{
#' last_quiz_id()
#' last_question_id()
#' }
#' @name last-ids
#' @export
last_quiz_id <- function() {
  if (!is.na(.CANVASQUIZ_ENV$LAST_QUIZ_ID)) {
    return(.CANVASQUIZ_ENV$LAST_QUIZ_ID)
  }
  quiz_df <- list_quizzes()
  if (nrow(quiz_df) == 0) {
    cli::cli_inform("No quizzes found in the course.")
    return(NA)
  }
  qid <- sort(quiz_df$id, decreasing = TRUE)[1]
  set_last_quiz_id(qid)
  return(qid)
}

#' @rdname last-ids
#' @export
last_question_id <- function() {
  .CANVASQUIZ_ENV$LAST_QUESTION_ID
}

.CANVASQUIZ_ENV <- new.env(parent = emptyenv())
.CANVASQUIZ_ENV$LAST_QUIZ_ID <- NA
.CANVASQUIZ_ENV$LAST_QUESTION_ID <- NA

set_last_quiz_id <- function(quiz_id) {
  .CANVASQUIZ_ENV$LAST_QUIZ_ID <- quiz_id
}
set_last_question_id <- function(question_id) {
  .CANVASQUIZ_ENV$LAST_QUESTION_ID <- question_id
}
get_last_question_id <- function() {
  .CANVASQUIZ_ENV$LAST_QUESTION_ID
}

#' Generate an HTML image tag for a file in a Canvas course
#' 
#' This function creates an HTML `<img>` tag that can be used to display an image file stored in a
#' Canvas course, for example in the text of a question. `upload_tag_img()` uploads the image with
#' [upload_file()] first.
#'
#' @param file_id The file ID of the image in Canvas.
#' @param width The width of the image (default is "100%").
#' @param class Optional CSS class to apply to the `<img>` tag.
#' @param course_id The ID of the Canvas course where the file is stored (default is taken from the environment variable `CANVASQUIZ_COURSE_ID`).
#' @param file_path The path to the image file to upload.
#' @param folder_id The ID of the folder to upload the file to. See [upload_file()].
#' @param url The canvas url. Defaults to the value of the `CANVASQUIZ_URL` environment variable.
#' @param token The canvas token. Defaults to the value of the `CANVASQUIZ_TOKEN` environment variable.
#' @return A character string containing the HTML `<img>` tag for the specified image file.
#' @examples
#' tag_img(678, width = "50%", course_id = 12345)
#' \dontrun{
#' upload_tag_img("figure.png", folder_id = 123)
#' }
#' @export
tag_img <- function(file_id, width = "100%", class = "", course_id = Sys.getenv("CANVASQUIZ_COURSE_ID")) {
  sprintf("<img width='%s' class='%s' src='/courses/%s/files/%s/preview'>", as.character(width), class, course_id, file_id)
}

#' Generate an HTML link to download a file in a Canvas course
#'
#' This function creates an HTML link that allows users to download a file stored in a Canvas
#' course. The link will point to the download URL for the specified file. `upload_tag_file()`
#' uploads the file with [upload_file()] first.
#'
#' @param file_id The file ID of the file in Canvas.
#' @param text The text to display for the download link (default is "Download").
#' @param file_path The path to the file to upload.
#' @param folder_id The ID of the folder to upload the file to. See [upload_file()].
#' @inheritParams quiz_questions
#' @return A character string containing the HTML link to download the specified file.
#' @examples
#' tag_file(678, text = "Download the data")
#' \dontrun{
#' upload_tag_file("data.csv", folder_id = 123)
#' }
#' @export
tag_file <- function(file_id, text = "Download") {
  sprintf("<a href='/files/%s/download'>%s</a>", file_id, text)
}

#' @rdname tag_file
#' @export
upload_tag_file <- function(file_path, text = "Download", folder_id = NULL, course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"), url = Sys.getenv("CANVASQUIZ_URL"), token = Sys.getenv("CANVASQUIZ_TOKEN")) {
  fid <- upload_file(file_path, folder_id, course_id, url, token)
  tag_file(fid, text = text)
}

#' @rdname tag_img
#' @export
upload_tag_img <- function(file_path, width = "100%", class = "", folder_id = NULL, course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"), url = Sys.getenv("CANVASQUIZ_URL"), token = Sys.getenv("CANVASQUIZ_TOKEN")) {
  fid <- upload_file(file_path, folder_id, course_id, url, token)
  tag_img(fid, width, class, course_id)
}

convert_time <- function(.data, col, tz = Sys.timezone()) {
  if(col %in% names(.data)) {
    .data[[col]] <- as.POSIXct(.data[[col]], tz = "UTC", format = "%Y-%m-%dT%H:%M:%OSZ")
    attr(.data[[col]], "tzone") <- tz
  }
  .data
}

#' Open a quiz or the question banks in a web browser
#'
#' `open_quiz()` opens a quiz in 'Canvas'. `open_quiz_bank()` opens the course's question banks.
#'
#' @param quiz_id The id of the quiz to open. Defaults to the most recently created quiz; see
#'   [last_quiz_id()].
#' @inheritParams quiz_questions
#' @return `NULL`, invisibly. Called to open the page.
#' @examples
#' \dontrun{
#' open_quiz(12345)
#' open_quiz_bank()
#' }
#' @export
open_quiz <- function(quiz_id = last_quiz_id(), 
                      course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"), 
                      url = Sys.getenv("CANVASQUIZ_URL"), 
                      token = Sys.getenv("CANVASQUIZ_TOKEN")) {
  utils::browseURL(paste0(url, "/courses/", course_id, "/quizzes/", quiz_id))
  invisible(NULL)
}

#' @rdname open_quiz
#' @export
open_quiz_bank <- function(course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"), 
                      url = Sys.getenv("CANVASQUIZ_URL"), 
                      token = Sys.getenv("CANVASQUIZ_TOKEN")) {
  utils::browseURL(paste0(url, "/courses/", course_id, "/question_banks"))
  invisible(NULL)
}