# Last changes — ORM migration

## What we did today

- Reviewed the six ORM tickets and traced question creation and submission editing through the existing repositories.
- Added `PersistenceEngine#insert`. It reads the table and columns from the Ruby model, builds a prepared insert through `QueryBuilder`, and executes it through `Database`. MariaDB generates the primary key, which the engine sets on the entity and returns.
- Migrated question creation to the ORM. `QuestionsService` still validates the label and resolves the question type through the repository, then builds a `Question` and passes it to the engine. The existing form and redirect work with this path. Reads, edits, and deletes still use the repository.
- Added `[QueryBuilder]` logs for insert and select inputs and an `[ORM] Created question id=...` log after a successful insert.
- Declared the model relationships. `Question` belongs to `QuestionType` through `question_type_id` and to `Questionnaire` through `questionnaire_id`. `Questionnaire` has many questions through `questionnaire_id`.

## Verification

- The suite that runs without MariaDB passed with 17 tests and 57 assertions.
- A Rack check with a simulated database confirmed that a blank label returns 422 and adding `What's Ruby?` returns a 303 redirect. Following it returned 200 and displayed the new question.

## Next step

Use the relationship metadata to generate the question list query. Preserve the existing inner join with `question_types`, the `question_type_description` field, and the order by `question_id`. Then verify the insert and read flow against an isolated MariaDB test database.
