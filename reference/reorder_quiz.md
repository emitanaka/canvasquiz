# Reorder the questions and groups in a quiz

Sets the order in which a quiz shows its questions and question groups.
Canvas ignores the `position` of
[`create_question()`](http://emitanaka.org/canvasquiz/reference/create_question.md),
and adds each new question or group after the others, so use this to put
them in order: for example, a question for the student's working after
each question group.

## Usage

``` r
reorder_quiz(
  ids,
  type = "question",
  quiz_id = last_quiz_id(),
  course_id = Sys.getenv("CANVASQUIZ_COURSE_ID"),
  url = Sys.getenv("CANVASQUIZ_URL"),
  token = Sys.getenv("CANVASQUIZ_TOKEN")
)
```

## Arguments

- ids:

  The ids of the questions and groups, in the order to show them.

- type:

  For each id, `"question"` or `"group"`: one value, or one for each id.

- quiz_id:

  The id of the quiz to reorder.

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

The quiz id, invisibly.

## Details

List every question and group at the top level of the quiz, but not the
questions inside a group: a question listed here is taken out of its
group.

## Examples

``` r
if (FALSE) { # \dontrun{
create_quiz("Arithmetic")
intro <- create_question("Answer every question.", answer_none(), points = 0)
group_id <- create_question_group("Addition")
create_question("What is 2 + 2?", answer_num(4), quiz_group_id = group_id)
working <- create_question("Show your working.", answer_essay(), points = 0)
reorder_quiz(
  c(intro$question_id, group_id, working$question_id),
  type = c("question", "group", "question")
)
} # }
```
