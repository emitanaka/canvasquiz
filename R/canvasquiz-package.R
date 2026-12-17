#' @keywords internal
"_PACKAGE"

#' @importFrom rlang .data .env
NULL

# Column names of Canvas API responses, used inside dplyr and tidyr verbs
utils::globalVariables(c(
  "answers", "assessment_question_id", "attempt", "correct", "created_at",
  "end_at", "finished_at", "flagged", "html_url", "id", "name", "position",
  "question_id", "question_name", "question_text", "question_type", "quiz_id",
  "score", "sis_user_id", "started_at", "submission_history", "submission_id",
  "text", "user_id"
))
