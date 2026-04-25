import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../models/category.dart'; // Import ini penting buat nampilin kategori
import '../database/database_helper.dart';

class TodoFormScreen extends StatefulWidget {
  final Todo? todo;

  const TodoFormScreen({super.key, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  bool _isSaving = false;

  // Variabel untuk menyimpan pilihan Kategori dan Deadline (Soal 3 & 5)
  List<Category> _categories = [];
  int? _selectedCategoryId;
  String? _deadlineDate;

  bool get _isEditMode => widget.todo != null;

  @override
  void initState() {
    super.initState();
    _loadCategories(); // Muat kategori dari database

    // Jika mode edit, isi field dengan data tugas yang sudah ada
    if (_isEditMode) {
      _titleController.text = widget.todo!.title;
      _descController.text = widget.todo!.description;
      _selectedCategoryId = widget.todo!.categoryId; // Load kategori lama
      _deadlineDate = widget.todo!.deadline; // Load deadline lama
    }
  }

  // Fungsi untuk mengambil daftar kategori dari SQLite
  Future<void> _loadCategories() async {
    final categories = await _dbHelper.getAllCategories();
    setState(() {
      _categories = categories;
    });
  }

  // Fungsi memunculkan popup Kalender untuk pilih Deadline (Soal 3)
  Future<void> _pickDeadline() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(), // Minimal hari ini
      lastDate: DateTime(2100),
    );
    if (pickedDate != null) {
      setState(() {
        // Mengubah format jadi YYYY-MM-DD
        _deadlineDate =
            "${pickedDate.year}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')}";
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _saveTodo() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      if (_isEditMode) {
        // Mode penyuntingan: perbarui tugas yang sudah ada
        final updatedTodo = Todo(
          id: widget.todo!.id,
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          isDone: widget.todo!.isDone,
          createdAt: widget.todo!.createdAt,
          deadline: _deadlineDate, // Simpan perubahan deadline
          categoryId: _selectedCategoryId, // Simpan perubahan kategori
        );
        await _dbHelper.updateTodo(updatedTodo);
      } else {
        // Mode tambah: buat tugas baru
        final newTodo = Todo(
          title: _titleController.text.trim(),
          description: _descController.text.trim(),
          createdAt: DateTime.now().toIso8601String(),
          deadline: _deadlineDate, // Simpan deadline
          categoryId: _selectedCategoryId, // Simpan kategori
        );
        await _dbHelper.insertTodo(newTodo);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan tugas: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditMode ? 'Edit Tugas' : 'Tambah Tugas')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            // Ditambah ini biar layar bisa di-scroll kalau keyboard muncul
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul Tugas',
                    hintText: 'Masukkan judul tugas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul tugas tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descController,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    hintText: 'Masukkan deskripsi tugas',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),

                // --- BAGIAN DROPDOWN PILIH KATEGORI (SOAL 5) ---
                DropdownButtonFormField<int>(
                  value: _selectedCategoryId,
                  decoration: const InputDecoration(
                    labelText: 'Kategori Tugas',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedCategoryId = value;
                    });
                  },
                  hint: const Text('Pilih Kategori'),
                ),
                const SizedBox(height: 16),

                // --- BAGIAN PILIH KALENDER DEADLINE (SOAL 3) ---
                ListTile(
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  title: Text(
                    _deadlineDate == null
                        ? 'Atur Deadline (Opsional)'
                        : 'Deadline: $_deadlineDate',
                  ),
                  trailing: const Icon(
                    Icons.calendar_today,
                    color: Colors.deepPurple,
                  ),
                  onTap: _pickDeadline,
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _isSaving ? null : _saveTodo,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _isEditMode ? 'Simpan Perubahan' : 'Tambah Tugas',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
