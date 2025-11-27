import 'package:flutter/material.dart';
import '../model/todo.dart';
import '../service/todo_service.dart';
import 'todo_add_page.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  _TodoListPageState createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final TodoService _todoService = TodoService();
  Future<List<Todo>>? _todos;
  final Set<int> _selectedIds = {}; // store selected todo IDs

  @override
  void initState() {
    super.initState();
    _fetchTodos();
  }

  void _fetchTodos() {
    setState(() {
      _todos = _todoService.fetchTodos();
    });
  }

  void _deleteSelected() async {
    for (var id in _selectedIds) {
      await _todoService.deleteTodo(id);
    }

    _selectedIds.clear();
    _fetchTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Todos'),
        actions: [
          if (_selectedIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: _deleteSelected,
            )
        ],
      ),
      body: FutureBuilder<List<Todo>>(
        future: _todos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No todos available.'));
          } else {
            final todos = snapshot.data!;
            return ListView.builder(
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];
                return CheckboxListTile(
                  value: _selectedIds.contains(todo.id),
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        _selectedIds.add(todo.id);
                      } else {
                        _selectedIds.remove(todo.id);
                      }
                    });
                  },
                  title: Text(todo.title),
                  subtitle: Text("Completed: ${todo.completed}"),
                );
              },
            );
          }
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TodoAddPage()),
          ).then((_) => _fetchTodos());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
