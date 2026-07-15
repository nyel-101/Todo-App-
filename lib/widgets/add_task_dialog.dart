import 'package:flutter/material.dart';
import '../widgets/about_app_dialog.dart';
class AddTaskDialog extends StatefulWidget {
  final Function(String title, String category, String priority, DateTime? dueDate) onAdd;

  const AddTaskDialog({super.key, required this.onAdd});

  @override
  State<AddTaskDialog> createState() => _AddTaskDialogState();
}

class _AddTaskDialogState extends State<AddTaskDialog> {
  final TextEditingController _controller = TextEditingController();
  String category = 'General';
  String priority = 'Normal';
  DateTime? dueDate;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Add New Task '),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Task title',
                prefixIcon: Icon(Icons.favorite, color: Colors.blueAccent),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButton<String>(
              value: category,
              isExpanded: true,
              items: ['General', 'Work', 'Personal', 'Shopping']
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => category = val!),
            ),
            DropdownButton<String>(
              value: priority,
              isExpanded: true,
              items: ['High', 'Normal', 'Low']
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (val) => setState(() => priority = val!),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (picked != null) {
                  setState(() => dueDate = picked);
                }
              },
              child: Text(dueDate != null
                  ? "Due: ${dueDate!.day}/${dueDate!.month}/${dueDate!.year}"
                  : "Pick Due Date"),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            if (_controller.text.isNotEmpty) {
              widget.onAdd(_controller.text, category, priority, dueDate);
              Navigator.pop(context);
            }
          },
          child: const Text('Add Task '),
        ),
      ],
    );
  }
}