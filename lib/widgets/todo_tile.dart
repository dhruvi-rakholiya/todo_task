import 'package:flutter/material.dart';

import '../models/todo.dart';

class TodoTile extends StatefulWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final bool showDragHandle;

  const TodoTile({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    this.showDragHandle = false,
  });

  @override
  State<TodoTile> createState() => _TodoTileState();
}

class _TodoTileState extends State<TodoTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            leading: GestureDetector(
              onTap: widget.onToggle,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: widget.todo.isDone ? const Color(0xFF4CAF50) : Colors.transparent,
                  border: Border.all(
                    color: widget.todo.isDone
                        ? const Color(0xFF4CAF50)
                        : const Color(0xFF6A11CB).withOpacity(0.5),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: widget.todo.isDone
                    ? const Icon(Icons.check, size: 20, color: Colors.white)
                    : null,
              ),
            ),
            title: Text(
              widget.todo.title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                decoration: widget.todo.isDone ? TextDecoration.lineThrough : TextDecoration.none,
                color: widget.todo.isDone ? Colors.grey : const Color(0xFF2D3748),
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.showDragHandle)
                  Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: const Icon(Icons.drag_indicator, color: Colors.grey, size: 20),
                  ),
                if (widget.todo.note != null && widget.todo.note!.trim().isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _expanded = !_expanded;
                      });
                    },
                    child: Icon(
                      _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: const Color(0xFF6A11CB),
                    ),
                  ),
              ],
            ),
          ),
          // Expandable note
          if (_expanded && widget.todo.note != null && widget.todo.note!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6A11CB).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notes, size: 16, color: Color(0xFF6A11CB)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.todo.note!,
                        style: const TextStyle(color: Color(0xFF4A5568), fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
