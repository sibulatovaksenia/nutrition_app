import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/meal.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  // сінглтон
  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  // посилання 
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // ініціалізація 
  Future<Database> _initDatabase() async {
    //  шлях до папки
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'nutrition_diary.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE meals(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        calories INTEGER NOT NULL,
        date TEXT NOT NULL,
        category TEXT NOT NULL,
        imagePath TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE water_logs(
        date TEXT PRIMARY KEY, 
        glasses INTEGER NOT NULL
      )
    ''');
    
  }

  // додавання 
  Future<int> insertMeal(Meal meal) async {
    final db = await database;
    return await db.insert('meals', meal.toMap());
  }

  // видалення 
  Future<int> deleteMeal(int id) async {
    final db = await database;
    return await db.delete('meals', where: 'id = ?', whereArgs: [id]);
  }

  //  за конкретну дату
  Future<List<Meal>> getMealsByDate(String date) async {
    final db = await database;
    final result = await db.query('meals', where: 'date = ?', whereArgs: [date]);
    return result.map((map) => Meal.fromMap(map)).toList();
  }

  // отримання всіх записів
  Future<List<Meal>> getAllMeals() async {
    final db = await database;
    final result = await db.query('meals', orderBy: 'date DESC, id DESC');
    return result.map((map) => Meal.fromMap(map)).toList();
  }

  // оновлення запису
  Future<int> updateMeal(Meal meal) async {
    final db = await database;
    return await db.update(
      'meals',
      meal.toMap(),
      where: 'id = ?',
      whereArgs: [meal.id],
    );
  }
  
  // к-сть води за конкретну дату
  Future<int> getWaterForDate(String date) async {
    final db = await database;
    final result = await db.query(
      'water_logs',
      where: 'date = ?',
      whereArgs: [date],
    );
    if (result.isNotEmpty) {
      return result.first['glasses'] as int;
    }
    return 0;
  }

  // оновлення к-сть води
  Future<void> updateWater(String date, int glasses) async {
    final db = await database;
    await db.insert(
      'water_logs',
      {'date': date, 'glasses': glasses},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, int>> getAllWaterHistory() async {
    final db = await database;
    final result = await db.query('water_logs');
    
    Map<String, int> history = {};
    for (var row in result) {
      history[row['date'] as String] = row['glasses'] as int;
    }
    return history;
  }

  // видалення
  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('meals');
  }


}