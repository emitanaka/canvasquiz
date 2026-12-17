# Add questions from a question bank to a quiz

Adds a question group to the quiz that Canvas fills from a question
bank: each student gets `n` questions from the bank, picked at random.
As with
[`create_question_group()`](http://emitanaka.org/canvasquiz/reference/create_question_group.md),
Canvas adds the group after the quiz's other questions and groups; use
[`reorder_quiz()`](http://emitanaka.org/canvasquiz/reference/reorder_quiz.md)
to change the order.

## Usage

``` r
add_question_from_bank(
  quiz_id,
  bank_id,
  title = NULL,
  n = 1L,
  points = 1L,
  course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"),
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
)
```

## Arguments

- quiz_id:

  The id of the quiz to add questions to.

- bank_id:

  The id of the question bank to pull questions from.

- title:

  The name of the group. Students don't see it. If `NULL` (default), the
  group is created without a name.

- n:

  The number of questions each student gets from the bank. Defaults to
  `1`.

- points:

  The number of points each question picked from the bank is worth.
  Defaults to `1`.

- course_id:

  The course id. Defaults to the value of the `CANVASQUIZ_COURSE_ID`
  environment variable.

- url:

  The canvas url. Defaults to the value of the `CANVASQUIZ_URL`
  environment variable.

- token:

  The canvas token. Defaults to the value of the `CANVASQUIZ_TOKEN`
  environment variable.

## Value

The id of the new group, invisibly.

## Examples

``` r
if (FALSE) { # \dontrun{
qid <- create_quiz("Arithmetic")
add_question_from_bank(qid, bank_id = 678, title = "From the bank", n = 2)
} # }
```
