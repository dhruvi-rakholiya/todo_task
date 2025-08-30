# todo_task

A Flutter-based Todo app that allows users to manage tasks with features like adding, deleting,
marking as completed, reordering, and searching. This project demonstrates state management with
`Provider`, persistent storage with `SharedPreferences`, and responsive design using
`flutter_screenutil`.

---

## Design Choices

1. **State Management**
    - Used `Provider` for lightweight and reactive state management.
    - `TodoProvider` handles all business logic: adding, deleting, toggling, reordering, searching,
      and filtering todos.

2. **Persistent Storage**
    - Implemented `SharedPreferences` via `TodoStorage` service to save todos locally.
    - Maintains task order and allows the app to restore the last state on restart.

3. **Responsive Design**
    - Used `flutter_screenutil` to ensure the UI scales properly on different mobile devices.
    - All text sizes, paddings, and dimensions adapt based on screen size.

4. **User Experience (UX)**
    - Swipe left on a task to delete.
    - Drag handle to reorder tasks.
    - Completed tasks can be expanded to view notes.
    - Search and filter tasks (All / Active / Completed).
    - Smooth page transitions when adding a new task.

5. **Code Structure**
    - `models/` → Defines the Todo model.
    - `providers/` → Manages app state.
    - `services/` → Handles persistence.
    - `screens/` → Contains `HomeScreen` and `AddTodoScreen`.
    - `widgets/` → Custom reusable UI components like `TodoTile`.

---

## Getting Started

### Prerequisites

- Flutter SDK >= 3.0
- Android Studio / VS Code
- A connected mobile device or emulator

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/dhruvi-rakholiya/todo_task.git
   cd todo_task

2. Install dependencies:
   flutter pub get

3. Run the app:
   flutter run