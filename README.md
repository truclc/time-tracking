# Time Tracking App (final_project)

This is a minimal Flutter time-tracking app skeleton created for the final project.

Features implemented:
- List time entries
- Add time entries (project, task, date, hours, notes)
- Persist projects, tasks and entries locally using `shared_preferences`
- Manage projects and tasks (add / delete)

Quick start

1. Ensure Flutter is installed and on your PATH.
2. From project root run:

```bash
flutter pub get
flutter run
```

Notes
- The project uses `shared_preferences` for local persistence.
- Models are in `lib/models/` and the provider is `lib/providers/time_entry_provider.dart`.
