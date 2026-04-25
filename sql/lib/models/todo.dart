class Todo {
  final int? id;
  final String title;
  final String description;
  final String createdAt;
  final bool isDone;
  final String? deadline;
  final int? categoryId; // Tambahan untuk Soal 5

  Todo({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.isDone = false,
    this.deadline,
    this.categoryId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt,
      'isDone': isDone ? 1 : 0,
      'deadline': deadline,
      'categoryId': categoryId,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      createdAt: map['createdAt'],
      isDone: map['isDone'] == 1,
      deadline: map['deadline'],
      categoryId: map['categoryId'],
    );
  }
}
