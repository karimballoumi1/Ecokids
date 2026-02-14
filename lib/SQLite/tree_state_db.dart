import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../JsonModels/tree_state_model.dart';

class TreeStateDatabase {
  static final TreeStateDatabase _instance = TreeStateDatabase._internal();
  static Database? _database;

  // Private constructor
  TreeStateDatabase._internal();

  // Factory constructor to return the same instance
  factory TreeStateDatabase() => _instance;

  // Initialize the database
  Future<Database> get database async {
    if (_database != null) {
      if (_database!.isOpen) {
        return _database!;
      }
      await _database!.close();
      _database = null;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // Initialize the database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'tree_states.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDb,
    );
  }

  // Create the database table
  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS tree_states (
        id TEXT PRIMARY KEY,
        timestamp TEXT NOT NULL,
        treeType TEXT NOT NULL,
        healthMetrics TEXT NOT NULL,
        imagePath TEXT,
        geminiAdvice TEXT,
        healthScore REAL
      )
    ''');
  }

  // Create a new tree state
  Future<int> createTreeState(TreeState treeState) async {
    final db = await database;
    return await db.insert(
      'tree_states',
      treeState.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Get all tree states
  Future<List<TreeState>> getAllTreeStates() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('tree_states');
    return List.generate(maps.length, (i) {
      return TreeState.fromMap(maps[i]);
    });
  }

  // Get a specific tree state by ID
  Future<TreeState?> getTreeState(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'tree_states',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return TreeState.fromMap(maps.first);
    }
    return null;
  }

  // Update a tree state
  Future<int> updateTreeState(TreeState treeState) async {
    final db = await database;
    return await db.update(
      'tree_states',
      treeState.toMap(),
      where: 'id = ?',
      whereArgs: [treeState.id],
    );
  }

  // Delete a tree state
  Future<int> deleteTreeState(String id) async {
    final db = await database;
    return await db.delete(
      'tree_states',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Close the database
  Future<void> close() async {
    if (_database == null) return;
    if (_database!.isOpen) {
      await _database!.close();
    }
    _database = null;
  }
}
