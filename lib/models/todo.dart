class Todo {
  final String id;
  final String title;
  final String? note;
  bool isDone;
  int order; // Add order field

  Todo({
    required this.id,
    required this.title,
    this.note,
    this.isDone = false,
    this.order = 0, // Initialize order
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'note': note,
    'isDone': isDone,
    'order': order, // Include order in JSON
  };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
    id: json['id'],
    title: json['title'],
    note: json['note'],
    isDone: json['isDone'],
    order: json['order'] ?? 0, // Load order from JSON
  );
}