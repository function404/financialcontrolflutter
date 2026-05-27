import 'package:floor/floor.dart';
import 'package:flutter/material.dart';
import 'database/app_database.dart';
import 'repositories/lancamento_repository.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Injeção do callback para ativar as chaves estrangeiras (PRAGMA)
  final database = await $FloorAppDatabase.databaseBuilder('app_database.db')
    .addCallback(Callback(
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON');
      },
    ))
    .build();

  final repository = LancamentoRepository(database.lancamentoDao);

  runApp(MyApp(database: database, repository: repository));
}

class MyApp extends StatelessWidget {
  final AppDatabase database;
  final LancamentoRepository repository;

  const MyApp({
    super.key,
    required this.database,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle Financeiro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: HomeScreen(database: database, repository: repository),
    );
  }
}