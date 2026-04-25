import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/todo.dart';
import '../models/category.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'todo_database.db');
    return await openDatabase(
      path,
      version: 3, // Naik ke versi 3
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Buat Tabel Kategori
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    // Buat Tabel Todos dengan Foreign Key
    await db.execute('''
      CREATE TABLE todos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isDone INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        deadline TEXT,
        categoryId INTEGER,
        FOREIGN KEY (categoryId) REFERENCES categories (id) ON DELETE SET NULL
      )
    ''');

    // Insert Kategori Awal (Agar tidak kosong saat demo)
    await db.insert('categories', {'name': 'Kuliah'});
    await db.insert('categories', {'name': 'Pribadi'});
    await db.insert('categories', {'name': 'Kerja'});
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      // 1. Buat Tabel Kategori jika belum ada
      await db.execute(
        'CREATE TABLE IF NOT EXISTS categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL)',
      );

      // 2. Tambahkan kolom categoryId ke tabel todos (pakai try-catch biar ga error kalau kolom udah ada)
      try {
        await db.execute('ALTER TABLE todos ADD COLUMN categoryId INTEGER');
      } catch (e) {
        print("Kolom categoryId mungkin sudah ada: $e");
      }

      // 3. PENTING: Isi data kategori awal biar dropdown-nya nggak kosong/mati
      // Cek dulu apakah kategorinya kosong
      final List<Map<String, dynamic>> existingCats = await db.query(
        'categories',
      );
      if (existingCats.isEmpty) {
        await db.insert('categories', {'name': 'Kuliah'});
        await db.insert('categories', {'name': 'Pribadi'});
        await db.insert('categories', {'name': 'Kerja'});
      }
    }
  }

  // Ambil data dengan Filter Status, Search, dan Kategori (Soal 4 & 5)
  Future<List<Map<String, dynamic>>> getFilteredTodos(
    String keyword,
    String status,
    int? catId,
  ) async {
    final db = await database;
    String whereClause = '';
    List<dynamic> whereArgs = [];

    // Filter Status
    if (status == 'Selesai') {
      whereClause = 'todos.isDone = 1';
    } else if (status == 'Belum Selesai') {
      whereClause = 'todos.isDone = 0';
    }

    // Filter Keyword
    if (keyword.isNotEmpty) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'todos.title LIKE ?';
      whereArgs.add('%$keyword%');
    }

    // Filter Kategori
    if (catId != null) {
      if (whereClause.isNotEmpty) whereClause += ' AND ';
      whereClause += 'todos.categoryId = ?';
      whereArgs.add(catId);
    }

    // JOIN dengan tabel kategori untuk ambil nama kategori
    return await db.rawQuery('''
      SELECT todos.*, categories.name as categoryName 
      FROM todos 
      LEFT JOIN categories ON todos.categoryId = categories.id
      ${whereClause.isNotEmpty ? 'WHERE ' + whereClause : ''}
      ORDER BY todos.createdAt DESC
    ''', whereArgs);
  }

  Future<List<Category>> getAllCategories() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) => Category.fromMap(maps[i]));
  }

  Future<int> insertTodo(Todo todo) async {
    final db = await database;
    return await db.insert('todos', todo.toMap());
  }

  // Fungsi untuk memperbarui data tugas (Update) - TAMBAHKAN INI
  Future<int> updateTodo(Todo todo) async {
    final db = await database;
    return await db.update(
      'todos',
      todo.toMap(),
      where: 'id = ?',
      whereArgs: [todo.id],
    );
  }

  Future<int> toggleTodoStatus(int id, bool isDone) async {
    final db = await database;
    return await db.update(
      'todos',
      {'isDone': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await database;
    return await db.delete('todos', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearCompletedTodos() async {
    final db = await database;
    await db.delete('todos', where: 'isDone = 1');
  }
}
