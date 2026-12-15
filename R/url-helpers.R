canvas_url <- function(
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
) {
  httr2::request(paste0(url, "/api/v1/")) |>
    httr2::req_auth_bearer_token(token) |>
    httr2::req_error(body = canvas_error_message)
}

# Canvas explains a failed request in the response body, e.g. "Expired access token." for a 401.
# httr2 adds this to its error, which otherwise only gives the HTTP status.
canvas_error_message <- function(resp) {
  body <- tryCatch(httr2::resp_body_json(resp), error = function(e) NULL)
  if (!is.list(body)) return(NULL)
  errors <- body$errors
  msgs <- if (is.list(errors) && is.null(names(errors))) {
    # e.g. {"errors": [{"message": "Expired access token."}]}
    vapply(errors, function(e) if (is.list(e)) e$message %||% "" else as.character(e), character(1))
  } else if (is.list(errors)) {
    # e.g. {"errors": {"title": [{"message": "is too long"}]}}
    unlist(lapply(names(errors), function(field) {
      paste(field, unlist(lapply(errors[[field]], function(e) if (is.list(e)) e$message else e)))
    }))
  } else {
    body$message
  }
  msgs <- msgs[nzchar(msgs %||% character())]
  if (length(msgs) == 0) return(NULL)
  paste("Canvas says:", msgs)
}

course_url <- function(
  course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"),
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
) {
  canvas_url(url, token) |>
    httr2::req_url_path_append(paste0("courses/", course_id, "/"))
}

quizzes_url <- function(
  course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"),
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
) {
  course_url(course_id, url, token) |>
    httr2::req_url_path_append("quizzes/")
}
