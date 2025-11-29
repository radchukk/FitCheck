import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:fitcheck/models/user_model.dart';
import 'package:fitcheck/models/client_model.dart';
import 'package:fitcheck/models/workout_model.dart';
import 'package:fitcheck/models/workout_template_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitcheck.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const textTypeNull = 'TEXT';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL';

    await db.execute('''
      CREATE TABLE users ( 
        id $idType, 
        email $textType,
        password $textType,
        firstName $textType,
        lastName $textType,
        photoPath $textTypeNull,
        weight $realType,
        height $realType,
        birthDate $textTypeNull,
        specialization $textTypeNull,
        gender $textTypeNull
      )
    ''');

    await db.execute('''
      CREATE TABLE clients ( 
        id $idType, 
        trainerId $intType,
        firstName $textType,
        lastName $textType,
        notes $textTypeNull,
        photoPath $textTypeNull,
        gender $textType,
        birthDate $textTypeNull
      )
    ''');

    await db.execute('''
      CREATE TABLE workouts ( 
        id $idType, 
        clientId $intType,
        date $textType,
        startTime $textType, 
        endTime $textType,
        description $textType,
        notes $textTypeNull,
        isCompleted $intType,
        difficulty $textType,
        muscleGroup $textType
      )
    ''');

    await db.execute('''
      CREATE TABLE templates ( 
        id $idType, 
        title $textType,
        description $textType,
        muscleGroup $textType,
        difficulty $textType,
        durationMinutes $intType
      )
    ''');

    await _insertSampleTemplates(db);

    print("Таблиці створено та наповнено!");
  }

  Future<void> _insertSampleTemplates(Database db) async {
    final samples = [
      WorkoutTemplate(
        title: "Full Body для новачків",
        description: "1. Присідання: 3x15\n2. Віджимання: 3x10\n3. Випади: 3x12 (на кожну ногу)\n4. Планка: 3x30 сек\n5. Джампінг джек: 3x20",
        muscleGroup: "Все тіло",
        difficulty: "Початковий",
        durationMinutes: 45,
      ),
      WorkoutTemplate(
        title: "День ніг (Силовий)",
        description: "1. Присідання зі штангою: 4x8\n2. Жим ногами: 4x10\n3. Румунська тяга: 3x12\n4. Розгинання ніг: 3x15\n5. Підйом на носки: 4x20",
        muscleGroup: "Ноги",
        difficulty: "Середній",
        durationMinutes: 60,
      ),
      WorkoutTemplate(
        title: "Кардіо інтенсив",
        description: "1. Біг на доріжці: 10 хв\n2. Берпі: 4x15\n3. Скакалка: 3x2 хв\n4. Велотренажер: 15 хв інтервально",
        muscleGroup: "Кардіо",
        difficulty: "Високий",
        durationMinutes: 40,
      ),
      WorkoutTemplate(
        title: "Здорова спина",
        description: "1. Гіперекстензія: 3x15\n2. Тяга верхнього блоку: 3x12\n3. Тяга гантелі в нахилі: 3x12\n4. Човник: 3x15",
        muscleGroup: "Спина",
        difficulty: "Початковий",
        durationMinutes: 45,
      ),
    ];

    for (var t in samples) {
      await db.insert('templates', t.toMap());
    }
  }

  Future<int> registerUser(User user) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'email = ?', whereArgs: [user.email]);
    if (result.isNotEmpty) throw Exception('Користувач з таким email вже існує');
    return await db.insert('users', user.toMap());
  }

  Future<User?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'email = ? AND password = ?', whereArgs: [email, password]);
    if (result.isNotEmpty) return User.fromMap(result.first);
    return null;
  }

  Future<int> updateUser(User user) async {
    final db = await instance.database;
    return await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<User?> getUser(int id) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return User.fromMap(result.first);
    return null;
  }

  Future<void> updatePassword(String email, String newPassword) async {
    final db = await instance.database;
    final result = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (result.isEmpty) throw Exception('Користувача з таким email не знайдено');
    await db.update('users', {'password': newPassword}, where: 'email = ?', whereArgs: [email]);
  }

  Future<int> addClient(Client client) async {
    final db = await instance.database;
    return await db.insert('clients', client.toMap());
  }

  Future<int> updateClient(Client client) async {
    final db = await instance.database;
    return await db.update('clients', client.toMap(), where: 'id = ?', whereArgs: [client.id]);
  }

  Future<void> deleteClient(int clientId) async {
    final db = await instance.database;

    await db.transaction((txn) async {

      await txn.delete(
        'workouts',
        where: 'clientId = ?',
        whereArgs: [clientId],
      );

      await txn.delete(
        'clients',
        where: 'id = ?',
        whereArgs: [clientId],
      );
    });
  }

  Future<Client?> getClient(int id) async {
    final db = await instance.database;
    final result = await db.query('clients', where: 'id = ?', whereArgs: [id]);
    if (result.isNotEmpty) return Client.fromMap(result.first);
    return null;
  }

  Future<List<Client>> getClients(int trainerId) async {
    final db = await instance.database;
    final result = await db.query('clients', where: 'trainerId = ?', whereArgs: [trainerId], orderBy: 'lastName ASC');
    return result.map((json) => Client.fromMap(json)).toList();
  }

  Future<List<Client>> getRecentClients(int trainerId, int limit) async {
    final db = await instance.database;
    final result = await db.query(
      'clients',
      where: 'trainerId = ?',
      whereArgs: [trainerId],
      orderBy: 'id DESC',
      limit: limit,
    );
    return result.map((json) => Client.fromMap(json)).toList();
  }

  Future<int> addWorkout(Workout workout) async {
    final db = await instance.database;
    return await db.insert('workouts', workout.toMap());
  }

  Future<int> updateWorkout(Workout workout) async {
    final db = await instance.database;
    return await db.update('workouts', workout.toMap(), where: 'id = ?', whereArgs: [workout.id]);
  }

  Future<int> deleteWorkout(int id) async {
    final db = await instance.database;
    return await db.delete('workouts', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateWorkoutStatus(int id, bool isCompleted) async {
    final db = await instance.database;
    return await db.update('workouts', {'isCompleted': isCompleted ? 1 : 0}, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Workout>> getClientWorkouts(int clientId) async {
    final db = await instance.database;
    final result = await db.query('workouts', where: 'clientId = ?', whereArgs: [clientId], orderBy: 'date ASC');
    return result.map((json) => Workout.fromMap(json)).toList();
  }

  Future<List<Map<String, dynamic>>> getTrainerSchedule(int trainerId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT 
        w.id, w.date, w.startTime, w.endTime, w.description, w.notes, w.isCompleted,
        c.firstName, c.lastName
      FROM workouts w
      INNER JOIN clients c ON w.clientId = c.id
      WHERE c.trainerId = ?
      ORDER BY w.date ASC
    ''', [trainerId]);
    return result;
  }

  Future<int> getTotalWorkoutsCount(int trainerId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT COUNT(*) as count 
      FROM workouts w
      INNER JOIN clients c ON w.clientId = c.id
      WHERE c.trainerId = ?
    ''', [trainerId]);
    return result.first['count'] as int;
  }

  Future<int> addTemplate(WorkoutTemplate template) async {
    final db = await instance.database;
    return await db.insert('templates', template.toMap());
  }

  Future<List<WorkoutTemplate>> getTemplates() async {
    final db = await instance.database;
    final result = await db.query('templates', orderBy: 'title ASC');
    return result.map((json) => WorkoutTemplate.fromMap(json)).toList();
  }

  Future<int> updateTemplate(WorkoutTemplate template) async {
    final db = await instance.database;
    return await db.update('templates', template.toMap(), where: 'id = ?', whereArgs: [template.id]);
  }

  Future<int> deleteTemplate(int id) async {
    final db = await instance.database;
    return await db.delete('templates', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteDatabaseFile() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'fitcheck.db');
    await deleteDatabase(path);
    _database = null;
  }
}