# canvasquiz

The canvasquiz package provides functions to interact with the Canvas
LMS API, specifically for constructing quizzes and retrieving quiz data.
This package allows you to write the quizzes in R and directly push them
to Canvas, as well as retrieve quiz statistics and results for analysis.

Note that this package only supports Classic Quizzes in Canvas, not New
Quizzes.

## Installation

You can install the development version of canvasquiz from
[GitHub](https://github.com/) with:

``` r

# install.packages("pak")
pak::pak("emitanaka/canvasquiz")
```

## Usage

``` r

library(canvasquiz)
```

### Set environment variables

In the R environment, you can set the following environment variables to
avoid having to specify them in each function call:

``` r

Sys.setenv(CANVASQUIZ_COURSE_ID = "your_course_id")
Sys.setenv(CANVASQUIZ_URL = "https://your_canvas_instance.instructure.com")
Sys.setenv(CANVASQUIZ_TOKEN = "your_access_token")
```

Or set this in your `.Renviron` file for persistence across sessions.
You can use the `usethis` package to edit your `.Renviron` file:

``` r

usethis::edit_r_environ()
```

The URL is the base URL of your Canvas instance, e.g. at ANU it is
`https://canvas.anu.edu.au`.

The access token can be generated in your Canvas account settings under
“Approved Integrations”.

The course ID can be found in the URL of your course in Canvas. For
example if your course URL is `https://canvas.anu.edu.au/courses/12345`,
then the course ID is `12345`.

### Creating a quiz

``` r

qid <- create_quiz(title = "Quiz 1", 
                   description = "This assessment is 30 minutes with only one attempt.",
                   quiz_type = "practice_quiz",
                   attempts = attempt_options(n = 1, time = 30))
```

The output will be the quiz ID of the newly created quiz. Use this quiz
ID to add questions to the quiz. If the quiz ID is not specified, the
question will be added to the most recently created quiz.

#### Numerical question

The exact value match:

``` r

create_question("What is 2 + 2?",
                answers = answer_num(4),
                points = 1,
                quiz_id = qid)
```

The value match with a tolerance:

``` r

create_question("What is the square root of 2?",
                answers = answer_num(sqrt(2), tol = 0.1),
                points = 1,
                quiz_id = qid)
```

The value match with a specified number of decimal places:

``` r

create_question("What is the square root of 2?",
                answers = answer_num_precision(sqrt(2), precision = 1),
                points = 1,
                quiz_id = qid)
```

The value match within a specified range:

``` r

create_question("What is the value of pi?",
                answers = answer_num_range(3.14, 3.15),
                points = 1,
                quiz_id = qid)
```

#### Multiple choice question

A multiple choice question with one correct answer:

``` r

create_question("Which of the following are prime numbers?",
                answers = answer_mcq("2", choices = c("2", "10", "12")),
                quiz_id = qid)
```

A multiple choice question with multiple correct answers:

``` r

create_question("Which of the following are prime numbers?",
                answers = answer_mcq(c("2", "3", "5"), choices = c("2", "3", "4", "5")),
                quiz_id = qid)
```

#### True/False question

``` r

create_question("The Earth is flat.",
                answers = answer_true_false(FALSE),
                quiz_id = qid)
```

#### Short answer question

``` r

create_question("What is the capital of France?",
                answers = answer_text("Paris"),
                quiz_id = qid)
```

#### Essay question

``` r

create_question("Describe the process of photosynthesis.",
                answers = answer_essay(),
                quiz_id = qid)
```

#### Matching question

``` r

create_question("Match the following countries with their capitals.",
                answers = answer_matching(
                  left = c("France", "Japan", "Australia"),
                  right = c("Paris", "Tokyo", "Canberra"),
                  extra_choices = c("Madrid", "Beijing", "Wellington")
                ),
                quiz_id = qid)
```

#### Multiple answers

Selecting answers from multiple dropdowns:

``` r

create_question(
    "Roses are [color1], violets are [color2].",
    answers = answer_multiple(
      dropdown(
        choices = c("red", "blue", "yellow"),
        correct = "red",
        id = "color1"
      ),
      dropdown(
        choices = c("red", "blue", "yellow"),
        correct = "blue",
        id = "color2"
      )
    )
  )
```

Fill in the blanks:

``` r

create_question(
    "Roses are [color1], violets are [color2].",
    answers = answer_multiple(
      fill_in_the_blank("red", id = "color1"),
      fill_in_the_blank("blue", id = "color2")
    )
  )
```

#### Upload a file

``` r

create_question("Upload a file with your answer.",
                answers = answer_upload_file(),
                quiz_id = qid)
```

### Question groups

A question group holds several questions, and Canvas gives each student
`n` of them, picked at random, so different students can get different
questions. Create the group with
[`create_question_group()`](http://emitanaka.org/canvasquiz/reference/create_question_group.md),
then add questions to it by giving its id as `quiz_group_id` in
[`create_question()`](http://emitanaka.org/canvasquiz/reference/create_question.md):

``` r

gid <- create_question_group("Addition", n = 1, points = 2, quiz_id = qid)

create_question("What is 2 + 2?",
                answers = answer_num(4),
                quiz_id = qid,
                quiz_group_id = gid)

create_question("What is 3 + 5?",
                answers = answer_num(8),
                quiz_id = qid,
                quiz_group_id = gid)
```

Each student gets one of the two questions, worth 2 points. The group’s
`points` applies to every question picked from it, whatever the
question’s own `points`. Students don’t see the group’s title.

To see the groups in a quiz:

``` r

list_question_groups(quiz_id = qid)
```

Canvas adds each new question or group after everything already in the
quiz. To change the order, use
[`reorder_quiz()`](http://emitanaka.org/canvasquiz/reference/reorder_quiz.md);
see
[`?reorder_quiz`](http://emitanaka.org/canvasquiz/reference/reorder_quiz.md)
for an example.

#### Questions from a question bank

To have Canvas pick the questions from one of the course’s question
banks instead, use
[`add_question_from_bank()`](http://emitanaka.org/canvasquiz/reference/add_question_from_bank.md).
The bank’s id is the number at the end of its URL in Canvas: for
example, `678` in
`https://canvas.anu.edu.au/courses/12345/question_banks/678`.

``` r

add_question_from_bank(quiz_id = qid,
                       bank_id = 678,
                       title = "Questions from the bank",
                       n = 2,
                       points = 1)
```

Each student gets 2 questions picked at random from the bank, each worth
1 point.

### Writing quiz with mathematics

Writing LaTeX in Canvas quizzes via the API involves inserting LaTeX
code within specific delimiters—\\ and \\ for inline,
``` math
 and 
```
for display mode—directly into the HTML content fields of quiz
questions. Canvas automatically renders this LaTeX via KaTeX, which
supports standard mathematical notation.

``` r

create_question("What is the value of \\(\\pi\\) to two decimal places?",
                answers = answer_num_precision(3.14, precision = 2),
                quiz_id = qid)
```

### Retrieving quiz data

Quiz statistics:

``` r

quiz_statistics(quiz_id = qid)
```

Quiz results with user information:

``` r

quiz_results(quiz_id = qid)
```

Question-level statistics:

``` r

quiz_submissions(quiz_id = qid)
```
