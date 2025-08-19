# taskmanagementapp

TaskManagementApp is a small Flutter-based project for tracking tasks and subtasks
within projects. It includes features such as creating/updating tasks and
subtasks, exporting task data to Excel, and simple role-based permissions.

This README covers quick setup, how the code is organized, recent design
decisions (including trade-offs), and pointers for extending the app.

## Quick setup

Prerequisites
- Flutter SDK (tested with Flutter 3.x / stable channel)
- Dart SDK (bundled with Flutter)
- Platform tools for iOS/Android if you plan to run on simulators/emulators

Basic steps

1. Install Flutter and ensure it's on your PATH.
2. From the project root run:

```bash
flutter pub get
flutter analyze
flutter run
```

Notes
- If you run into analyzer or test errors, they may be due to placeholder
	test configuration in `test/widget_test.dart` (some required constructor
	args are missing). That file can be adjusted or tests can be skipped during
	development.

## Project structure (high level)

- `lib/` — application code
	- `core/` — constants, theme and small shared utilities
	- `data/` — data models, local datasource and repository implementations
	- `domain/` — entities and repository interfaces
	- `presentation/` — Flutter UI, pages, widgets and BLoC classes
- `assets/`, `ios/`, `android/`, `web/`, `linux/`, `macos/`, `windows/` — platform
	folders created by Flutter

Key files
- `lib/presentation/pages/task_detail_page.dart` — task detail view. Includes
	edit/create dialogs for tasks and subtasks and Excel export functionality.
- `lib/presentation/blocs/task/task_bloc.dart` — BLoC events and handlers for
	task/subtask CRUD (used by some UI flows; note some dialogs call repositories
	directly in-place for simplicity).
- `lib/domain/repositories/task_repository.dart` — repository interface
- `lib/core/constants/app_constants.dart` — status/priority enumerations and labels

## Recent changes / features added

- Edit task details (title, description, status, priority, estimate/time spent)
	from the task detail page. Admins have full-edit permissions.
- Edit and create subtasks from the task detail page. Admins can create and
	fully edit subtasks; staff assigned to a subtask can update only its status.
- Role-based UI: `UserRole.admin` vs `UserRole.staff`. Admins see Add/Edit
	controls; staff only see status update controls for tasks/subtasks assigned
	to them.
- Status and priority fields use dropdowns populated from `AppConstants`.

## Design decisions and trade-offs

- Direct repository calls vs BLoC dispatch
	- Trade-off: Many dialogs call repository methods directly (e.g. `taskRepository.updateTask(...)`) and then `setState()` to refresh local FutureBuilders. This is simple and keeps the dialog self-contained.
	- Alternative: dispatch `UpdateTask`/`UpdateSubtask` events to `TaskBloc` for centralized state management and consistent refreshes across pages. That adds boilerplate but scales better for larger apps.

- UI updates via FutureBuilder + setState
	- Trade-off: The task detail page loads task and subtask lists using `FutureBuilder`. After updates we call `setState()` to refetch. This is straightforward but can cause redundant fetches. Using a single source of truth (BLoC or provider) would reduce duplicate loads.

- Permissions enforced in UI only
	- Current enforcement is UI-level: admin vs staff controls are hidden or shown. For production you should also enforce permissions in the repository or backend layer.

## How to extend

- Move update/create calls to `TaskBloc`: dispatch events and handle them in
	`lib/presentation/blocs/task/task_bloc.dart`. This will let you remove
	local repository calls from dialogs and rely on the bloc's `LoadTasks`
	to refresh data globally.
- Add validation to dialogs (required fields, numeric ranges) and better error
	handling (display server errors inline).
- Add integration tests for the task flows. The current `test/widget_test.dart`
	is a placeholder and needs to be updated with repository mocks.

## Notes about development state

- The code contains a few lints and analyzer infos (deprecated color
	references, 'use_build_context_synchronously' warnings). They are low-risk
	and are safe to progressively clean up. `flutter analyze` may show
	preexisting test-file errors; fixing `test/widget_test.dart` or excluding
	tests from analysis will clear those.

## Contact / next steps

If you want, I can:
- Refactor dialogs to dispatch Bloc events instead of calling repositories.
- Add validation and required-field enforcement to the create/update dialogs.
- Clean analyzer warnings (address use_build_context_synchronously and lints).

Tell me which follow-up you'd like and I'll implement it.
