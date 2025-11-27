import 'package:flutter/material.dart';
import '../model/todo.dart';
import '../service/todo_service.dart';

class TodoAddPage extends StatefulWidget {
  const TodoAddPage({super.key});

  @override
  _TodoAddPageState createState() => _TodoAddPageState();
}

class _TodoAddPageState extends State<TodoAddPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  bool _completed = false;

  final TodoService _todoService = TodoService();

  void _saveTodo() async {
    if (_formKey.currentState!.validate()) {
      Todo newTodo = Todo(
        id: 0,           // ignored by JSONPlaceholder
        userId: 1,       
        title: _titleController.text,
        completed: _completed,
      );

      await _todoService.createTodo(newTodo);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Todo")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Title"),
                validator: (value) =>
                    value == null || value.isEmpty ? "Enter a title" : null,
              ),

              SwitchListTile(
                title: const Text("Completed"),
                value: _completed,
                onChanged: (value) => setState(() => _completed = value),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saveTodo,
                child: const Text("Save"),
              )
            ],
          ),
        ),
      ),
    );
  }
}
