# Some tests create and delete real quizzes in Canvas, with the credentials in
# the CANVASQUIZ_* environment variables. They run only when
# CANVASQUIZ_LIVE_TESTS is "true", so R CMD check, CRAN and anyone else running
# the tests never change a Canvas course by accident.
skip_unless_live <- function() {
  testthat::skip_on_cran()
  testthat::skip_if_not(
    identical(Sys.getenv("CANVASQUIZ_LIVE_TESTS"), "true"),
    "Set CANVASQUIZ_LIVE_TESTS=true to run the tests that change Canvas"
  )
}
