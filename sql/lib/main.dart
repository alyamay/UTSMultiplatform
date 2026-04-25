import 'package:flutter/material.dart';
import 'screens/todo_list_screen.dart';

void main() {
  // Memastikan binding Flutter diinisialisasi sebelum memanggil platform channel (seperti SQLite)
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'To-Do List SQLite',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TodoListScreen(), // Memanggil layar utama
    );
  }
}
