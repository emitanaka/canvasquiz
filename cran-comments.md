## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

## Test environments

* local macOS 27.2 (aarch64), R 4.5.2
* win-builder: Windows Server 2022 (x86_64), R-devel (2026-12-16 r91107 ucrt)

## Examples, tests and vignettes

The package works with the API of the 'Canvas' learning management system.
Every API call needs a 'Canvas' site, an access token and a course, and most of
them create, change or delete quizzes in that course. So:

* Examples that call the API are wrapped in `\dontrun{}`. Examples of the
  functions that work offline, such as the answer and option helpers, run.
* Tests that call the API are skipped unless the environment variable
  `CANVASQUIZ_LIVE_TESTS` is `"true"`, and are always skipped on CRAN. The other
  tests use mocked responses and run on CRAN.
* The vignettes don't evaluate code that calls the API; the regrading vignette
  shows output from a test course as static text.
