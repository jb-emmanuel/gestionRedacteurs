import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../modele/redacteur.dart';

class DatabaseManager {
  static final DatabaseManager instance = DatabaseManager._internal();

  static Database? _database;

  DatabaseManager._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDatabase();
    return _database!;
  }

  // Initialisation de la base de données
  Future<Database> _initDatabase() async {
    String databasesPath = await getDatabasesPath();
    String path = join(databasesPath, "redacteurs.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // Création de la table
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE redacteurs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        email TEXT NOT NULL
      )
    ''');
  }

  // ==========================
  // CREATE
  // ==========================
  Future<int> insertRedacteur(Redacteur redacteur) async {
    final db = await database;

    return await db.insert(
      'redacteurs',
      redacteur.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ==========================
  // READ
  // ==========================
  Future<List<Redacteur>> getAllRedacteurs() async {
    final db = await database;

    final List<Map<String, dynamic>> maps =
        await db.query('redacteurs', orderBy: 'nom ASC');

    return List.generate(
      maps.length,
      (index) => Redacteur.fromMap(maps[index]),
    );
  }

  // ==========================
  // UPDATE
  // ==========================
  Future<int> updateRedacteur(Redacteur redacteur) async {
    final db = await database;

    return await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  // ==========================
  // DELETE
  // ==========================
  Future<int> deleteRedacteur(int id) async {
    final db = await database;

    return await db.delete(
      'redacteurs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Fermer la base
  Future<void> closeDatabase() async {
    final db = await database;
    db.close();
  }
}