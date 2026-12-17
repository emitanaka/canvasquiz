# Create a question group in a quiz

A question group holds questions, and Canvas gives each student `n` of
them, picked at random, so different students can get different
questions. Add questions to the group with
[`create_question()`](http://emitanaka.org/canvasquiz/reference/create_question.md),
with `quiz_group_id` set to the id this function returns. To pick the
questions from a question bank instead, use
[`add_question_from_bank()`](http://emitanaka.org/canvasquiz/reference/add_question_from_bank.md).

## Usage

``` r
create_question_group(
  title = NULL,
  n = 1L,
  points = 1L,
  quiz_id = last_quiz_id(),
  course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"),
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
)
```

## Arguments

- title:

  The name of the group. Students don't see it.

- n:

  The number of questions each student gets from the group. Defaults to
  `1`.

- points:

  The number of points each question picked from the group is worth,
  whatever its own points. Defaults to `1`.

- quiz_id:

  The id of the quiz to add the group to.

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

The id of the new group.

## Details

Canvas adds each new group after the quiz's other questions and groups.
Use
[`reorder_quiz()`](http://emitanaka.org/canvasquiz/reference/reorder_quiz.md)
to change the order.

## Examples

``` r
if (FALSE) { # \dontrun{
create_quiz("Arithmetic")
group_id <- create_question_group("Addition")
create_question("What is 2 + 2?", answer_num(4), quiz_group_id = group_id)
create_question("What is 3 + 5?", answer_num(8), quiz_group_id = group_id)
} # }
```
