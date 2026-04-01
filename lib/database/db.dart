import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DB {
  static final DB _instance = DB._internal();
  factory DB() => _instance;
  DB._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'caixa_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE produtos(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT,
        preco REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE caixas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data_abertura TEXT,
        data_fechamento TEXT,
        total REAL,
        aberto INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE vendas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cliente TEXT,
        total REAL,
        caixa_id INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE itens(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        descricao TEXT,
        quantidade INTEGER,
        valor REAL,
        venda_id INTEGER
      )
    ''');
  }
}