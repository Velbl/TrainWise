# Sheet schema (version 1)

The spreadsheet `TrainWise` in the Drive folder `TrainWise`. This describes
`lib/services/sheet_schema.dart`; change both in the same commit.

- One table per sheet, header in row 1, addressed only through named ranges.
  Table ranges have no last row, so they grow with the data.
- Every table ends with `id` (UUID), `updatedAt` and `deletedAt`.
- Columns in *italics* repeat a value from another table so a person can read
  the sheet. Restoring ignores them.
- The app is the only writer in v1; manual edits are not imported.
- `updatedAt` and `deletedAt` are in UTC. Other times are the local clock where
  they happened, so a workout never moves to another day.
- A deleted record keeps its row, with `deletedAt` filled in. A restore keeps it
  deleted. Planned sets that were never done aren't written.
- Suggested reps and the language are settings of the device, not in the sheet.
- The hidden `_App` sheet holds `App_SchemaVersion` and `App_TemplateVersion`.

| Sheet | Named range | Columns |
|---|---|---|
| Exercises | `Exercises_Table` | nameEn, nameSr, muscleGroup, type, defaultTrainingType, weightStep, note, archived, catalogId |
| Routines | `Routines_Table` | name, order, archived |
| Routine exercises | `RoutineExercises_Table` | *routine*, *exercise*, order, trainingType, targetSets, repsMin, repsMax, routineId, exerciseId |
| Workouts | `Workouts_Table` | *routine*, startedAt, finishedAt, feeling, note, routineId |
| Workout exercises | `WorkoutExercises_Table` | *date*, *exercise*, order, trainingType, feeling, note, workoutId, exerciseId |
| Sets | `Sets_Table` | *date*, *exercise*, *trainingType*, order, kg, reps, seconds, warmup, done, workoutExerciseId |
| Foods | `Foods_Table` | name, state, baseAmount, unit, usualAmount, pieceGrams, protein, kcal, carbs, fat, archived, fdcId |
| Meals | `Meals_Table` | name |
| Meal items | `MealItems_Table` | *meal*, *food*, amount, mealId, foodId |
| Food log | `FoodLog_Table` | date, name, amount, unit, protein, kcal, carbs, fat, foodId |
| Body log | `BodyLog_Table` | date, metric, value |
| Goals | `Goals_Table` | type, *exercise*, trainingType, target, targetReps, direction, startValue, startDate, targetDate, status, exerciseId |
