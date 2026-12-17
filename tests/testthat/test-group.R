# These tests don't contact Canvas: httr2 hands each request to a mock instead.

test_that("create_question_group() sends the group and returns its id", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response_json(body = list(quiz_groups = list(list(id = 42L, name = "Addition"))))
  })
  id <- create_question_group("Addition", n = 2L, points = 3L, quiz_id = 7,
                              course_id = 1, url = "https://canvas.example", token = "x")
  expect_equal(id, 42L)
  expect_match(sent$url, "/api/v1/courses/1/quizzes/7/groups$")
  expect_equal(sent$body$data$quiz_groups[[1]],
               list(name = "Addition", pick_count = 2L, question_points = 3L))
})

test_that("create_question_group() also reads a group that isn't in a list", {
  httr2::local_mocked_responses(function(req) httr2::response_json(body = list(id = 43L)))
  expect_equal(create_question_group("Addition", quiz_id = 7, course_id = 1,
                                     url = "https://canvas.example", token = "x"), 43L)
})

test_that("add_question_from_bank() sends the bank, returns the group id and names the ids", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response_json(body = list(quiz_groups = list(list(id = 44L))))
  })
  expect_message(
    id <- add_question_from_bank(7, bank_id = 678, title = "From the bank", n = 2L,
                                 course_id = 1, url = "https://canvas.example", token = "x"),
    "quiz ID 7 that picks 2 questions from bank ID 678"
  )
  expect_equal(id, 44L)
  expect_match(sent$url, "/api/v1/courses/1/quizzes/7/groups$")
  expect_equal(sent$body$data$quiz_groups[[1]],
               list(name = "From the bank", pick_count = 2L, question_points = 1L,
                    assessment_question_bank_id = 678))
})

test_that("reorder_quiz() sends the ids and types in order", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(204)
  })
  out <- reorder_quiz(c(10, 20, 11), type = c("group", "question", "group"), quiz_id = 7,
                      course_id = 1, url = "https://canvas.example", token = "x")
  expect_equal(out, 7)
  expect_match(sent$url, "/api/v1/courses/1/quizzes/7/reorder$")
  expect_equal(sent$body$data$order, list(list(id = 10, type = "group"),
                                          list(id = 20, type = "question"),
                                          list(id = 11, type = "group")))
})

test_that("reorder_quiz() recycles one type, and checks the types", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(204)
  })
  reorder_quiz(c(1, 2), quiz_id = 7, course_id = 1, url = "https://canvas.example", token = "x")
  expect_equal(vapply(sent$body$data$order, function(x) x$type, character(1)),
               c("question", "question"))
  expect_error(reorder_quiz(1:3, type = c("group", "question"), quiz_id = 7), "one for each id")
  expect_error(reorder_quiz(1, type = "bank", quiz_id = 7), "question")
})

test_that("errors include Canvas's explanation", {
  httr2::local_mocked_responses(function(req) {
    httr2::response_json(status_code = 401L, body = list(errors = list(list(
      message = "Expired access token.", expired_at = "2026-07-18T00:00:00Z"))))
  })
  expect_error(create_question_group("Addition", quiz_id = 7, course_id = 1,
                                     url = "https://canvas.example", token = "x"),
               "Canvas says: Expired access token.", fixed = TRUE)
})

test_that("errors keyed by field are explained too", {
  httr2::local_mocked_responses(function(req) {
    httr2::response_json(status_code = 400L,
                         body = list(errors = list(title = list(list(message = "is too long")))))
  })
  expect_error(reorder_quiz(1, quiz_id = 7, course_id = 1, url = "https://canvas.example", token = "x"),
               "Canvas says: title is too long", fixed = TRUE)
})

test_that("errors without a JSON body still work", {
  httr2::local_mocked_responses(function(req) httr2::response(500L))
  expect_error(reorder_quiz(1, quiz_id = 7, course_id = 1, url = "https://canvas.example", token = "x"),
               "500")
})
