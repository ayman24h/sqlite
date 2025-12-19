import 'package:flutter/material.dart';
import '../db/db_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final controller = TextEditingController();
  final DBHelper dbHelper = DBHelper();

  void showEditDialog(int id, String oldTitle) {
    final editController = TextEditingController(text: oldTitle);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Task'),
        content: TextField(controller: editController),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await dbHelper.updateTask(id, editController.text);
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'New Task',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          ElevatedButton(
            onPressed: () async {
              if (controller.text.isEmpty) return;
              await dbHelper.insertTask(controller.text);
              controller.clear();
              setState(() {});
            },
            child: const Text('Add Task'),
          ),

          Expanded(
            child: FutureBuilder(
              future: dbHelper.getTasks(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final tasks =
                    snapshot.data as List<Map<String, dynamic>>;

                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    final isDone = task['isDone'] == 1;

                    return Container(
                      color: isDone
                          ? Colors.green.withOpacity(0.2)
                          : null,
                      child: ListTile(
                        leading: Checkbox(
                          value: isDone,
                          onChanged: (value) async {
                            await dbHelper.toggleDone(
                              task['id'],
                              value! ? 1 : 0,
                            );
                            setState(() {});
                          },
                        ),
                        title: Text(
                          task['title'],
                          style: TextStyle(
                            decoration: isDone
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                showEditDialog(
                                  task['id'],
                                  task['title'],
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await dbHelper
                                    .deleteTask(task['id']);
                                setState(() {});
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
