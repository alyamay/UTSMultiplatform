import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../models/category.dart';
import '../database/database_helper.dart';
import 'todo_form_screen.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _todoMaps = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  String _filterStatus = 'Semua';
  int? _selectedCategoryId;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final cats = await _dbHelper.getAllCategories();
    setState(() => _categories = cats);
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    setState(() => _isLoading = true);
    // Memanggil fungsi pencarian yang sudah mendukung keyword, status, dan kategori
    final results = await _dbHelper.getFilteredTodos(
      _searchController.text,
      _filterStatus,
      _selectedCategoryId,
    );
    setState(() {
      _todoMaps = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My To-Do List'),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Hapus yang Selesai',
            onPressed: () async {
              await _dbHelper.clearCompletedTodos();
              _loadTodos();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // ==========================================
          // BAGIAN FILTER & SEARCH (INI YANG HILANG!)
          // ==========================================
          Container(
            color: Colors.deepPurple.withOpacity(0.05),
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Cari tugas...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (v) =>
                      _loadTodos(), // Search otomatis jalan pas ngetik
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Dropdown Filter Status (Soal 4)
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _filterStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          border: OutlineInputBorder(),
                        ),
                        items: ['Semua', 'Selesai', 'Belum Selesai']
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(
                                  s,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          setState(() => _filterStatus = v!);
                          _loadTodos();
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Dropdown Filter Kategori (Soal 5)
                    // Filter Kategori (Soal 5)
                    Expanded(
                      child: DropdownButtonFormField<int?>(
                        value: _selectedCategoryId,
                        isExpanded: true, // Tambahkan ini biar nggak sempit
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                          border: OutlineInputBorder(),
                        ),
                        // Tambahkan hint biar user tau kalau lagi loading
                        hint: const Text(
                          "Pilih",
                          style: TextStyle(fontSize: 12),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text(
                              'Semua',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                          ..._categories.map(
                            (c) => DropdownMenuItem(
                              value: c.id,
                              child: Text(
                                c.name,
                                style: const TextStyle(fontSize: 12),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (v) {
                          setState(() => _selectedCategoryId = v);
                          _loadTodos();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // DAFTAR TUGAS
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _todoMaps.isEmpty
                ? const Center(child: Text('Tugas tidak ditemukan'))
                : ListView.builder(
                    itemCount: _todoMaps.length,
                    itemBuilder: (context, index) {
                      final map = _todoMaps[index];
                      // Konversi Map dari SQLite ke Object Todo
                      final todo = Todo.fromMap(map);
                      final categoryName =
                          map['categoryName'] ?? 'Tanpa Kategori';

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: todo.isDone,
                            onChanged: (v) async {
                              await _dbHelper.toggleTodoStatus(todo.id!, v!);
                              _loadTodos();
                            },
                          ),
                          title: Text(
                            todo.title,
                            style: TextStyle(
                              decoration: todo.isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(todo.description),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  // Label Kategori (Soal 5)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade100,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      categoryName,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ),
                                  // Label Deadline (Soal 3)
                                  if (todo.deadline != null) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      '⏰ ${todo.deadline}',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () async {
                              await _dbHelper.deleteTodo(todo.id!);
                              _loadTodos();
                            },
                          ),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TodoFormScreen(todo: todo),
                              ),
                            );
                            _loadTodos();
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TodoFormScreen()),
          );
          _loadTodos();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
