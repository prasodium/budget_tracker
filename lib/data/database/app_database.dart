import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _database;

  static const String _dbName = 'budget.db';
  static const int _dbVersion = 3; // ⬅️ IMPORTANT: bump version

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,

      onCreate: (db, version) async {
        // TRANSACTIONS
        await db.execute('''
        CREATE TABLE transactions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          type TEXT,
          amount REAL,
          category TEXT,
          date TEXT,
          note TEXT
        )
        ''');

        // LOANS
        await db.execute('''
        CREATE TABLE loans(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          person_name TEXT,
          type TEXT,
          amount REAL,
          remaining_amount REAL,
          date TEXT,
          note TEXT
        )
        ''');
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
          CREATE TABLE loans(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            person_name TEXT,
            type TEXT,
            amount REAL,
            remaining_amount REAL,
            date TEXT,
            note TEXT
          )
          ''');
        }
      },
    );
  }
}
