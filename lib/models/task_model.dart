class TaskModel {
  int? id; // Idinagdag ang id para sa Primary Key ng Supabase
  String title;
  bool completed;
  String category;
  String priority;
  String? dueDate; // Tiyaking dueDate ang pangalan nito

  TaskModel({
    this.id,
    required this.title,
    this.completed = false,
    this.category = 'General',
    this.priority = 'Normal',
    this.dueDate,
  });

  // Gagamitin kapag magpapadala ng data sa Supabase (API CREATE / UPDATE)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'title': title,
      'completed': completed,
      'category': category,
      'priority': priority,
      'dueDate': dueDate, // Binago mula due_date para mag-match sa database box mo
    };

    if (id != null) {
      data['id'] = id;
    }
    return data;
  }

  // Gagamitin kapag kukuha ng data galing Supabase papuntang App (API READ)
  factory TaskModel.fromJson(Map<String, dynamic> json) => TaskModel(
    id: json['id'],
    title: json['title'] ?? '',
    completed: json['completed'] ?? false,
    category: json['category'] ?? 'General',
    priority: json['priority'] ?? 'Normal',
    dueDate: json['dueDate'], // Binago rin dito
  );
}