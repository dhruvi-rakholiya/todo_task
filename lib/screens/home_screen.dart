import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../providers/todo_provider.dart';
import '../widgets/todo_tile.dart';
import 'add_todo_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openAddTodoScreen(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const AddTodoScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Widget _buildDismissibleTile({
    required TodoProvider todoProvider,
    required todo,
    required int index,
    bool isCompletedSection = false,
  }) {
    return Dismissible(
      key: ValueKey(todo.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        todoProvider.showDeleteDialog(context, id: todo.id);
        return false;
      },
      background: Container(
        margin: EdgeInsets.symmetric(vertical: 6.h),
        padding: EdgeInsets.only(right: 20.w),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.r),
          gradient: const LinearGradient(
            colors: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
          ),
        ),
        child: Icon(Icons.delete, color: Colors.white, size: 28.sp),
      ),
      child: TodoTile(
        todo: todo,
        onToggle: () => todoProvider.toggleTodoById(todo.id),
        onDelete: () => todoProvider.showDeleteDialog(context, id: todo.id),
        showDragHandle: false,
      ),
    );
  }

  Widget _buildReorderableTile({
    required TodoProvider todoProvider,
    required todo,
    required int index,
  }) {
    return ReorderableDragStartListener(
      key: ValueKey("reorder-${todo.id}"),
      index: index,
      child: Dismissible(
        key: ValueKey("dismiss-${todo.id}"),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          todoProvider.showDeleteDialog(context, id: todo.id);
          return false;
        },
        background: Container(
          margin: EdgeInsets.symmetric(vertical: 6.h),
          padding: EdgeInsets.only(right: 20.w),
          alignment: Alignment.centerRight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            gradient: const LinearGradient(
              colors: [Color(0xFFFF5F6D), Color(0xFFFFC371)],
              begin: Alignment.centerRight,
              end: Alignment.centerLeft,
            ),
          ),
          child: Icon(Icons.delete, color: Colors.white, size: 28.sp),
        ),
        child: TodoTile(
          todo: todo,
          onToggle: () => todoProvider.toggleTodoById(todo.id),
          onDelete: () => todoProvider.showDeleteDialog(context, id: todo.id),
          showDragHandle: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    Provider.of<TodoProvider>(context, listen: false).disposeProvider();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todoProvider = Provider.of<TodoProvider>(context);
    final activeTodos = todoProvider.activeTodos;
    final completedTodos = todoProvider.completedTodos;
    final hasTodos = todoProvider.todos.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        toolbarHeight: 140.h,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Title + Add Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "My Tasks",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 28.sp,
                    color: const Color(0xFF2D3748),
                  ),
                ),
                if (hasTodos)
                  InkWell(
                    borderRadius: BorderRadius.circular(20.r),
                    onTap: () => _openAddTodoScreen(context),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 8.r,
                            offset: Offset(0, 4.h),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.add, color: Colors.white, size: 20.sp),
                          SizedBox(width: 6.w),
                          Text(
                            "Add Task",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(height: 20.h),

            /// Search + Filter
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10.r,
                    offset: Offset(0, 5.h),
                  ),
                ],
              ),
              child: TextField(
                controller: todoProvider.searchController,
                onChanged: todoProvider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: "Search tasks...",
                  hintStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14.sp),
                  prefixIcon: Icon(Icons.search, color: const Color(0xFF6A11CB), size: 22.sp),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25.r),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: Container(
                    margin: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6A11CB).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: PopupMenuButton<String>(
                      onSelected: todoProvider.setFilter,
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: "All",
                          child: Row(
                            children: [
                              Icon(Icons.filter_list, color: Color(0xFF6A11CB)),
                              SizedBox(width: 8),
                              Text("Show All"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "Active",
                          child: Row(
                            children: [
                              Icon(Icons.circle_outlined, color: Colors.orange),
                              SizedBox(width: 8),
                              Text("Only Active"),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: "Completed",
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text("Only Completed"),
                            ],
                          ),
                        ),
                      ],
                      icon: Icon(Icons.filter_list, color: const Color(0xFF6A11CB), size: 22.sp),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Builder(
          builder: (context) {
            if (!hasTodos) {
              return _buildEmptyState();
            }

            if (todoProvider.filter == "Completed") {
              if (completedTodos.isEmpty) {
                return _buildNoCompleted();
              }
              return ListView.builder(
                itemCount: completedTodos.length,
                itemBuilder: (context, index) => _buildDismissibleTile(
                  todoProvider: todoProvider,
                  todo: completedTodos[index],
                  index: index,
                  isCompletedSection: true,
                ),
              );
            }

            return _buildActiveTodosSection(todoProvider, activeTodos, completedTodos);
          },
        ),
      ),
    );
  }

  /// --- Helpers for readability ---
  Widget _buildEmptyState() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.task_alt, size: 100.sp, color: const Color(0xFF6A11CB).withOpacity(0.5)),
        SizedBox(height: 20.h),
        Text(
          "No tasks yet!",
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2D3748),
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          "Add your first task to get started",
          style: TextStyle(fontSize: 16.sp, color: Colors.grey),
        ),
        SizedBox(height: 30.h),
        ElevatedButton.icon(
          onPressed: () => _openAddTodoScreen(context),
          icon: const Icon(Icons.add, size: 22),
          label: const Text("Create Your First Task", style: TextStyle(fontSize: 16)),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF6A11CB),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 5,
          ),
        ),
      ],
    ),
  );

  Widget _buildNoCompleted() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.check_circle_outline, size: 80.sp, color: Colors.grey.shade300),
        SizedBox(height: 16.h),
        Text(
          "No completed tasks yet",
          style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.w500, color: Colors.grey),
        ),
        SizedBox(height: 8.h),
        Text(
          "Complete some tasks to see them here ✅",
          style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade500),
        ),
      ],
    ),
  );

  Widget _buildActiveTodosSection(
    TodoProvider todoProvider,
    List activeTodos,
    List completedTodos,
  ) {
    return Column(
      children: [
        if (activeTodos.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: 12.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.swipe_left, size: 18.sp, color: Colors.grey),
                SizedBox(width: 6.w),
                Text(
                  "Swipe left to delete",
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
                SizedBox(width: 16.w),
                Icon(Icons.drag_indicator, size: 18.sp, color: Colors.grey),
                SizedBox(width: 6.w),
                Text(
                  "Drag handle to reorder",
                  style: TextStyle(color: Colors.grey, fontSize: 12.sp),
                ),
              ],
            ),
          ),
        Expanded(
          child: activeTodos.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.celebration, size: 80.sp, color: Colors.orange.shade300),
                      SizedBox(height: 16.h),
                      Text(
                        "No active tasks!",
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2D3748),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        "Enjoy your free time 🎉",
                        style: TextStyle(fontSize: 16.sp, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ReorderableListView.builder(
                  itemCount: activeTodos.length,
                  onReorder: (oldIndex, newIndex) {
                    todoProvider.reorderTodos(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    return _buildReorderableTile(
                      todoProvider: todoProvider,
                      todo: activeTodos[index],
                      index: index,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
