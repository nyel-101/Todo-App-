import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task_model.dart';
import '../widgets/add_task_dialog.dart';
import 'login_page.dart';
import '../widgets/about_app_dialog.dart';

class TodoHome extends StatefulWidget {
  final VoidCallback toggleTheme;
  const TodoHome({super.key, required this.toggleTheme});

  @override
  State<TodoHome> createState() => _TodoHomeState();
}

class _TodoHomeState extends State<TodoHome> {
  final List<TaskModel> _tasks = [];
  final TextEditingController _editController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  int _overdueCount = 0;

  // Hawakan ang Supabase client instance
  final _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _fetchTasksFromCloud(); // Kukuha ng data online pagkabukas ng screen
  }

  @override
  void dispose() {
    _editController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // API READ: Kukuha ng mga tasks mula sa Supabase table
  Future<void> _fetchTasksFromCloud() async {
    try {
      final data = await _supabase.from('tasks').select();
      setState(() {
        _tasks.clear();
        _tasks.addAll((data as List).map((item) => TaskModel.fromJson(item)).toList());
      });
      _checkOverdueTasks();
    } catch (e) {
      debugPrint("Error fetching tasks: $e");
    }
  }

  // API CREATE: Magdadagdag ng bagong task sa cloud database
  Future<void> _addTaskToCloud(String title, String category, String priority, DateTime? dueDate) async {
    final newTask = TaskModel(
      title: title,
      category: category,
      priority: priority,
      dueDate: dueDate != null ? "${dueDate.day}/${dueDate.month}/${dueDate.year}" : null,
    );

    try {
      // Isasalpak ang data sa Supabase table mo
      await _supabase.from('tasks').insert(newTask.toJson());
      _fetchTasksFromCloud(); // I-refresh ang UI listahan
    } catch (e) {
      debugPrint("Error adding task: $e");
    }
  }

  // API UPDATE: Magpapalit ng completed status online
  Future<void> _toggleTaskStatusInCloud(int index, List<TaskModel> filteredList) async {
    final task = filteredList[index];
    try {
      await _supabase
          .from('tasks')
          .update({'completed': !task.completed})
          .match({'title': task.title}); // I-match gamit ang title identifier
      _fetchTasksFromCloud();
    } catch (e) {
      debugPrint("Error toggling task: $e");
    }
  }

  // API DELETE: Magbubura ng data sa cloud database
  Future<void> _deleteTaskFromCloud(int index, List<TaskModel> filteredList) async {
    final task = filteredList[index];
    try {
      await _supabase.from('tasks').delete().match({'title': task.title});
      _fetchTasksFromCloud();
    } catch (e) {
      debugPrint("Error deleting task: $e");
    }
  }

  // API UPDATE: Mag-eedit ng title ng task online
  Future<void> _editTaskTitleInCloud(String oldTitle, String newTitle) async {
    try {
      await _supabase.from('tasks').update({'title': newTitle}).match({'title': oldTitle});
      _fetchTasksFromCloud();
    } catch (e) {
      debugPrint("Error updating task: $e");
    }
  }

  void _checkOverdueTasks() {
    int count = 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var task in _tasks) {
      if (task.dueDate != null && !task.completed) {
        try {
          List<String> parts = task.dueDate!.split('/');
          DateTime taskDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
          if (taskDate.isBefore(today)) count++;
        } catch (_) {}
      }
    }
    setState(() => _overdueCount = count);
  }

  void _showNotificationPanel() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        List<TaskModel> overdueList = _tasks.where((task) {
          if (task.dueDate == null || task.completed) return false;
          try {
            List<String> parts = task.dueDate!.split('/');
            DateTime taskDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
            return taskDate.isBefore(today);
          } catch (_) {
            return false;
          }
        }).toList();

        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.notifications_active, color: Colors.blueAccent),
                  const SizedBox(width: 10),
                  Text('Overdue Dynamic Alerts', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              const Divider(height: 20),
              if (overdueList.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text("All set! No items are past due.")),
                )
              else
                Expanded(
                  child: ListView.builder(
                    itemCount: overdueList.length,
                    itemBuilder: (context, idx) {
                      return ListTile(
                        leading: const Icon(Icons.warning, color: Colors.orangeAccent),
                        title: Text(overdueList[idx].title, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text("Missed Date: ${overdueList[idx].dueDate}", style: const TextStyle(color: Colors.redAccent)),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _openAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTaskDialog(
        onAdd: (title, category, priority, dueDate) {
          _addTaskToCloud(title, category, priority, dueDate);
        },
      ),
    );
  }

  void _editTask(int index, List<TaskModel> filteredList) {
    final task = filteredList[index];
    _editController.text = task.title;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Task'),
        content: TextField(controller: _editController),
        actions: [
          TextButton(
            onPressed: () {
              if (_editController.text.isNotEmpty) {
                _editTaskTitleInCloud(task.title, _editController.text);
                _editController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = _tasks.where((task) {
      return task.title.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Planner '),
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => LoginPage(toggleTheme: widget.toggleTheme)),
            );
          },
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(icon: const Icon(Icons.notifications), onPressed: _showNotificationPanel),
              if (_overdueCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text('$_overdueCount',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center),
                  ),
                )
            ],
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Search Tasks"),
                  content: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(hintText: "Enter keyword"),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                ),
              );
            },
          ),
          // ---> DINI NAKABUTANG AN IMO BAG-O NGA ABOUT BUTTON <---
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About this App',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => const AboutAppDialog(),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.brightness_6), onPressed: widget.toggleTheme),
        ],
      ),
      body: filteredTasks.isEmpty
          ? const Center(child: Text("No tasks found. Add some!"))
          : ListView.builder(
        itemCount: filteredTasks.length,
        itemBuilder: (context, index) {
          final task = filteredTasks[index];
          return AnimatedOpacity(
            duration: const Duration(milliseconds: 500),
            opacity: task.completed ? 0.6 : 1.0,
            child: Card(
              color: task.completed ? Colors.blue[50] : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: Checkbox(
                  activeColor: Colors.blueAccent,
                  value: task.completed,
                  onChanged: (val) => _toggleTaskStatusInCloud(index, filteredTasks),
                ),
                title: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                    fontWeight: FontWeight.w600,
                    decoration: task.completed ? TextDecoration.lineThrough : TextDecoration.none,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (task.dueDate != null)
                      Text("Due: ${task.dueDate}", style: const TextStyle(color: Colors.blueAccent)),
                    Text("Category: ${task.category}"),
                    Text("Priority: ${task.priority}"),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'Edit') _editTask(index, filteredTasks);
                    if (value == 'Delete') _deleteTaskFromCloud(index, filteredTasks);
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'Edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'Delete', child: Text('Delete')),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: _openAddTaskDialog,
        child: const Icon(Icons.add, size: 28, color: Colors.white),
      ),
    );
  }
}