import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';

class TodoStorage {
  static late SharedPreferences prefs;
  static const String _key = 'todos';

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
  }

  static Future<void> saveTodos(List<Todo> todos) async {
    // Update order based on current position
    for (int i = 0; i < todos.length; i++) {
      todos[i].order = i;
    }

    final jsonList = todos.map((todo) => todo.toJson()).toList();
    await prefs.setString(_key, json.encode(jsonList));
  }

  static Future<List<Todo>> loadTodos() async {
    final data = prefs.getString(_key);
    if (data == null) return [];

    final List<dynamic> jsonList = json.decode(data);
    final todos = jsonList.map((json) => Todo.fromJson(json)).toList();

    // Sort by order to maintain the correct sequence
    todos.sort((a, b) => a.order.compareTo(b.order));

    return todos;
  }

  static Future<void> clearTodoStorage() async {
    await prefs.remove(_key);
  }
}