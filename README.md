# TugasKu Mobile — A Smart Assignment Planner for University Students

> **MVVM Architectural Design Pattern in Flutter** — Mobile Application and Development course assignment.

| | |
|---|---|
| **Student** | Nur Rachmad Abi Prasetya |
| **NIM** | 0706012424025 |
| **Course** | Mobile Application and Development |
| **Assignment** | Implementing MVVM Architectural Design Pattern in Flutter |

---

## Overview

University students receive assignments from many courses at once — announced through different channels, with different deadlines, and often remembered too late. **TugasKu Mobile** is an Android application that helps students **collect, organize, plan, and complete academic assignments on time**.

The app is the mobile continuation of the TugasKu web prototype. This assignment rebuilds the core experience in Flutter with a strict **MVVM (Model–View–ViewModel)** architecture using the `provider` package.

The problem it solves: deadlines are scattered, effort is hard to estimate, and students cannot easily see *what to work on next*. TugasKu answers that with urgency-based prioritization:

```text
remainingEffortHours = estimatedHours * (1 - progress)
urgency = remainingEffortHours / max(hoursUntilDeadline, 1)
```

## Features

### Task Management (Full CRUD)

- **Create** tasks with title, course, deadline, notes, and estimated effort.
- **Read** tasks in the Today and Upcoming lists.
- **Update** any field, progress (slider), and subtasks.
- **Delete** tasks (with confirmation dialog).
- **Mark complete/incomplete** via checkbox or progress at 100%.

Input validation (in the ViewModel, not the UI):

- Title cannot be empty.
- Deadline cannot be in the past.
- Estimated effort must be a number greater than 0 (max 100).
- Every field shows a clear message when invalid.

### Today & Upcoming

- **Today** — tasks due today *and overdue tasks* (kept visible and highlighted in red), sorted by urgency (highest first).
- **Upcoming** — tasks due after today, sorted by urgency then deadline.

### Quick Add

A simplified form (title, course, deadline, notes, estimated effort) reachable from the app bar — adding a task takes seconds.

### Task Details & Editing

Detail screen with deadline/effort/urgency chips, progress slider, subtask checklist (add/toggle/delete), notes, edit, complete, and delete.

### Courses

Manage courses with a name, lecturer, and a color from a fixed palette. Course colors appear as indicators on every task card and detail header.

### Smart Capture (Simplified)

The original proposal uses AI (Gemini via Firebase AI Logic). **This build implements a local text parser instead** — paste the assignment text, and it extracts a draft: title (first meaningful line), deadline (`20/07/2026`, `20-07-2026`, or `20 juli`), estimated hours (`5 jam`), and a matching course by keyword. The draft is shown for review, is **never saved without confirmation**, and continues into the normal form for editing.

> The full AI version requires Firebase configuration and credentials that are not part of this repository.

### Offline Storage

All data is persisted locally with **SharedPreferences** (JSON-encoded lists). Tasks and courses survive app restarts — verified by an automated test that creates a fresh repository instance and reads the data back. The repository layer is the only code that touches storage; ViewModels never access storage APIs directly.

## MVVM Architecture

```mermaid
flowchart TD
    V["View (Flutter widgets)<br/>TodayPage, UpcomingPage, TaskFormPage,<br/>TaskDetailPage, SmartCapturePage, CoursesPage"]
    VM["ViewModel (ChangeNotifier)<br/>TaskViewModel, CourseViewModel<br/>state · validation · business logic"]
    R["Repository<br/>TaskRepository, CourseRepository"]
    S["Data Source<br/>LocalStorageService (SharedPreferences)"]
    M["Model<br/>TaskModel, CourseModel, SubtaskModel"]

    V -->|"reads state via Consumer"| VM
    V -->|"calls methods (CRUD, toggle, progress)"| VM
    VM -->|"notifyListeners()"| V
    VM -->|"load / add / update / delete"| R
    R --> S
    R --> M
    M --- VM
```

Responsibilities:

| Layer | Files | Responsibility |
|---|---|---|
| **Model** | `lib/models/` | Data classes (`TaskModel`, `CourseModel`, `SubtaskModel`) with JSON serialization and derived getters (`urgency`, `remainingEffortHours`, `isOverdue`). No I/O. |
| **Repository** | `lib/repositories/` | CRUD + persistence via `LocalStorageService`. Cache in memory; writes through to storage. |
| **ViewModel** | `lib/viewmodels/` | Extends `ChangeNotifier`. Holds app state, validation rules, Today/Upcoming grouping, urgency sorting. Notifies views with `notifyListeners()`. Never imports Flutter widgets. |
| **View** | `lib/views/`, `lib/widgets/` | Pure presentation. Reads state with `Consumer`/`context.watch`, dispatches actions with `context.read`. No business logic. |

`Provider` wiring lives in `main.dart` (`MultiProvider` with two `ChangeNotifierProvider`s). `Provider.of` is avoided in favor of `Consumer` / `context.read` so widgets rebuild only where needed.

## Folder Structure

```text
lib/
├── main.dart                    # App entry: MaterialApp + MultiProvider + routes
├── models/
│   ├── task_model.dart          # Task entity + urgency formula + JSON
│   ├── course_model.dart        # Course entity + color
│   └── subtask_model.dart       # Subtask entity
├── repositories/
│   ├── task_repository.dart     # Task CRUD + persistence
│   └── course_repository.dart   # Course CRUD + palette
├── viewmodels/
│   ├── task_viewmodel.dart      # Task state, validation, Today/Upcoming logic
│   └── course_viewmodel.dart     # Course state + first-run seeding
├── views/
│   ├── home_page.dart           # Shell: bottom navigation + Quick Add
│   ├── today_page.dart          # Today + overdue, urgency-sorted
│   ├── upcoming_page.dart       # Future tasks
│   ├── task_form_page.dart      # Add / edit form (shared)
│   ├── task_detail_page.dart    # Details, progress, subtasks
│   ├── smart_capture_page.dart  # Local text parser → draft
│   └── courses_page.dart        # Course management
├── widgets/
│   ├── task_card.dart           # Reusable task list item
│   ├── empty_state.dart         # Empty list placeholder
│   └── progress_indicator_widget.dart
└── services/
    └── local_storage_service.dart  # The only file touching SharedPreferences

test/
├── models/task_model_test.dart
├── repositories/task_repository_test.dart
├── viewmodels/task_viewmodel_test.dart
└── widget_test.dart               # App smoke tests
```

## Installation

Prerequisites: Flutter SDK (≥ 3.3, developed on 3.44) and a connected device/emulator.

```bash
flutter pub get
flutter run
```

No additional setup is required — there are no Firebase credentials or environment variables in this project.

## Screenshots

Captured from a running Android emulator (Medium Phone, API 36):

| Today | Upcoming |
|---|---|
| ![Today](screenshots/01_today.png) | ![Upcoming](screenshots/02_upcoming.png) |

| Smart Capture | Courses |
|---|---|
| ![Smart Capture](screenshots/03_smart_capture.png) | ![Courses](screenshots/04_courses.png) |

## Testing

Executed with `flutter test` — **28 tests, all passing**:

- `task_model_test.dart` — JSON round-trip, urgency formula, overdue handling, effective progress, copyWith (7 tests).
- `task_repository_test.dart` — add/update/delete, unknown-id error, persistence across a fresh instance ("restart"), empty state (6 tests).
- `task_viewmodel_test.dart` — validation rules, CRUD, `notifyListeners` firing, Today/Upcoming grouping, urgency ordering, subtask lifecycle (13 tests).
- `widget_test.dart` — app boots, bottom navigation works, first-run course seed appears (3 tests).

`flutter analyze` reports **0 errors, 0 warnings** (1 stylistic info).

## Reflection

Building TugasKu Mobile taught me the real value of separating concerns. At first, the urgency formula and the Today/Upcoming filtering felt like things I could just compute inside the widget's build method — after all, they are only a few lines. But placing them in `TaskViewModel` with `ChangeNotifier` made the views almost trivial: every screen just reads the ViewModel state through `Consumer` and calls its methods, so when a task is toggled or deleted, every list updates without any manual wiring. The hardest part was keeping the layers honest. It was tempting to reach for `SharedPreferences` directly inside a widget, but forcing all storage access through `LocalStorageService` and the repositories paid off when I wrote the tests — I could test the repository with a mock, and the ViewModel with plain assertions, without launching a UI. The simplified Smart Capture parser was also a useful compromise: it keeps the product idea from the proposal alive without inventing Firebase credentials. If I continue this project, I would add plan-based reminders and real AI capture, both of which need a backend.

## Notes on Scope

- No AI/Firebase integration is active in this build; Smart Capture uses a local parser (documented above).
- No push notifications/reminders yet — the proposal's plan-based reminders require platform scheduling work beyond this assignment's MVVM scope.
- Data is stored locally per device; there is no sync.
