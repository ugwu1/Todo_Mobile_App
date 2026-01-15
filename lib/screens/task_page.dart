import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:todo_assignment/model/tasks.dart';

class TaskPage extends StatefulWidget {
  const TaskPage({super.key});

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  double? _deviceHeight, _deviceWidth;
  String? content;
  Box? _box;

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        title: const Text(
          "Daily Planner",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: _tasksWidget(),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurple,
        onPressed: displayTaskPop,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _tasksWidget() {
    return FutureBuilder(
      future: Hive.openBox("tasks"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          _box = snapshot.data;
          return _todoList();
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _todoList() {
    if (_box!.isEmpty) {
      return const Center(
        child: Text(
          "No tasks yet \nTap + to add one",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    List tasks = _box!.values.toList();

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        var task = Tasks.fromMap(tasks[index]);

        return Card(
          elevation: 4,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(
              task.todo,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                decoration:
                task.done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(
              task.timeStamp.toLocal().toString().split('.')[0],
            ),

            // MARK DONE ICON
            leading: IconButton(
              icon: Icon(
                task.done
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                color: task.done ? Colors.green : Colors.grey,
              ),
              onPressed: () {
                task.done = !task.done;
                _box!.putAt(index, task.toMap());
                setState(() {});
              },
            ),

            // DELETE ICON
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                _showDeleteDialog(index);
              },
            ),
          ),
        );
      },
    );
  }

  // DELETE CONFIRMATION
  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text("Delete Task"),
          content:
          const Text("Are you sure you want to delete this task?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                _box!.deleteAt(index);
                setState(() {});
                Navigator.pop(context);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
  }

  void displayTaskPop() {
    content = null;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: const Text("Add New Task"),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(
              hintText: "Enter your task",
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              content = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
              ),
              onPressed: () {
                if (content != null &&
                    content!.trim().isNotEmpty) {
                  var task = Tasks(
                    todo: content!,
                    timeStamp: DateTime.now(),
                    done: false,
                  );
                  _box!.add(task.toMap());
                  setState(() {});
                }
                Navigator.pop(context);
              },
              child: const Text("Add"),
            ),
          ],
        );
      },
    );
  }
}
