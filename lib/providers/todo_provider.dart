import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/todo_storage.dart';

class TodoProvider with ChangeNotifier {
  final List<Todo> _todos = [];
  String _filter = "All";
  final TextEditingController searchController = TextEditingController();
  String _searchQuery = "";

  List<Todo> get todos => _todos;

  List<Todo> get activeTodos {
    final filtered = _filteredTodos;
    return filtered.where((todo) => !todo.isDone).toList();
  }

  List<Todo> get completedTodos {
    final filtered = _filteredTodos;
    return filtered.where((todo) => todo.isDone).toList();
  }

  String get filter => _filter;

  List<Todo> get _filteredTodos {
    if (_searchQuery.isEmpty) {
      return _todos;
    }
    return _todos.where((todo) =>
    todo.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        (todo.note != null && todo.note!.toLowerCase().contains(_searchQuery.toLowerCase()))
    ).toList();
  }

  TodoProvider() {
    loadTodos();
  }

  Future<void> loadTodos() async {
    await TodoStorage.init();
    final loaded = await TodoStorage.loadTodos();
    _todos
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> _saveTodos() async {
    await TodoStorage.saveTodos(_todos);
  }

  void addTodo(String title, {String? note}) {
    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      note: note,
    );
    _todos.insert(0, newTodo);
    _saveTodos();
    notifyListeners();
  }

  void toggleTodoById(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      _todos[index].isDone = !_todos[index].isDone;
      _saveTodos();
      notifyListeners();
    }
  }

  void deleteTodoById(String id) {
    _todos.removeWhere((todo) => todo.id == id);
    _saveTodos();
    notifyListeners();
  }

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void showDeleteDialog(BuildContext context, {required String id}) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Task"),
        content: const Text("Are you sure you want to delete this task?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              deleteTodoById(id);
              Navigator.of(ctx).pop();
            },
            child: const Text(
              "Delete",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void disposeProvider() {
    searchController.dispose();
  }


  void reorderTodos(int oldIndex, int newIndex) {
    // Get list of active todos
    final activeTodos = _todos.where((todo) => !todo.isDone).toList();

    if (oldIndex < 0 || oldIndex >= activeTodos.length ||
        newIndex < 0 || newIndex > activeTodos.length) {
      return;
    }

    // Adjust newIndex if dragging down
    if (newIndex > oldIndex) newIndex--;

    final todoToMove = activeTodos[oldIndex];

    // Remove from original position
    _todos.removeWhere((t) => t.id == todoToMove.id);

    // Now find *all active todos* again in correct order
    final updatedActive = _todos.where((t) => !t.isDone).toList();

    // If dropping at end, just append
    if (newIndex >= updatedActive.length) {
      // Insert before the first completed todo (if any)
      final completedIndex = _todos.indexWhere((t) => t.isDone);
      if (completedIndex == -1) {
        _todos.add(todoToMove);
      } else {
        _todos.insert(completedIndex, todoToMove);
      }
    } else {
      // Insert before the todo currently at newIndex
      final beforeTodo = updatedActive[newIndex];
      final insertAt = _todos.indexWhere((t) => t.id == beforeTodo.id);
      _todos.insert(insertAt, todoToMove);
    }

    _saveTodos();
    notifyListeners();
  }

}