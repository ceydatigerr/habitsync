import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models.dart';

class SqlHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'habit_sync.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL,
            password TEXT NOT NULL
          )
        ''');


        await db.execute('''
          CREATE TABLE habits (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            emoji TEXT NOT NULL,
            color TEXT NOT NULL,
            goal_value REAL NOT NULL,
            unit TEXT NOT NULL,
            days TEXT NOT NULL,
            created_at TEXT NOT NULL,
            archived_at TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE progress (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habit_id TEXT NOT NULL,
            date TEXT NOT NULL,
            value REAL NOT NULL,
            FOREIGN KEY (habit_id) REFERENCES habits (id) ON DELETE CASCADE,
            UNIQUE(habit_id, date)
          )
        ''');

        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
      },
    );
  }

  static Future<void> saveUser({
    required String name,
    required String email,
    required String password,
  }) async {
    final db = await database;
    final existing = await db.query('users', limit: 1);

    if (existing.isEmpty) {
      await db.insert('users', {
        'name': name,
        'email': email,
        'password': password,
      });
    } else {
      await db.update(
        'users',
        {'name': name, 'email': email, 'password': password},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    }
  }

  static Future<Map<String, String>> loadUser() async {
    final db = await database;
    final result = await db.query('users', limit: 1);

    if (result.isEmpty) {
      return {
        'name': 'Toprak',
        'email': 'toprak@example.com',
        'password': 'password123'
      };
    }
    return {
      'name': result.first['name'] as String,
      'email': result.first['email'] as String,
      'password': result.first['password'] as String,
    };
  }


  static Future<void> saveHabit(Habit habit) async {
    final db = await database;

    await db.insert(
      'habits',
      {
        'id': habit.id,
        'name': habit.name,
        'emoji': habit.emoji,
        'color': habit.color,
        'goal_value': habit.goalValue,
        'unit': habit.unit.name,
        'days': habit.days.join(','),
        'created_at': habit.createdAt.toIso8601String(),
        'archived_at': habit.archivedAt?.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    for (var entry in habit.history.entries) {
      await db.insert(
        'progress',
        {
          'habit_id': habit.id,
          'date': entry.key,
          'value': entry.value,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }


  static Future<void> saveHabits(List<Habit> habits) async {
    final db = await database;

    await db.transaction((txn) async {
      for (var habit in habits) {
        await txn.insert(
          'habits',
          {
            'id': habit.id,
            'name': habit.name,
            'emoji': habit.emoji,
            'color': habit.color,
            'goal_value': habit.goalValue,
            'unit': habit.unit.name,
            'days': habit.days.join(','),
            'created_at': habit.createdAt.toIso8601String(),
            'archived_at': habit.archivedAt?.toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        for (var entry in habit.history.entries) {
          await txn.insert(
            'progress',
            {
              'habit_id': habit.id,
              'date': entry.key,
              'value': entry.value,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      }
    });
  }


  static Future<List<Habit>> loadHabits() async {
    final db = await database;
    final habitMaps = await db.query('habits');
    List<Habit> habits = [];

    for (var habitMap in habitMaps) {
      final progressMaps = await db.query(
        'progress',
        where: 'habit_id = ?',
        whereArgs: [habitMap['id']],
      );

      Map<String, double> history = {};
      for (var progressMap in progressMaps) {
        history[progressMap['date'] as String] = progressMap['value'] as double;
      }


      DateTime createdAt;
      if (habitMap['created_at'] != null) {
        createdAt = DateTime.parse(habitMap['created_at'] as String);
      } else {
        createdAt = DateTime.now();
      }

      DateTime? archivedAt;
      if (habitMap['archived_at'] != null) {
        archivedAt = DateTime.parse(habitMap['archived_at'] as String);
      }

      habits.add(Habit(
        id: habitMap['id'] as String,
        name: habitMap['name'] as String,
        emoji: habitMap['emoji'] as String,
        color: habitMap['color'] as String,
        goalValue: habitMap['goal_value'] as double,
        unit: HabitUnit.values.firstWhere(
              (e) => e.name == habitMap['unit'],
          orElse: () => HabitUnit.liters,
        ),
        days: (habitMap['days'] as String).split(','),
        createdAt: createdAt,
        archivedAt: archivedAt,
        history: history,
      ));
    }
    return habits;
  }

  static Future<void> deleteHabit(String habitId) async {
    final db = await database;
    await db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
  }

  static Future<void> saveThemeMode(bool isDark) async {
    final db = await database;
    await db.insert(
      'settings',
      {'key': 'isDarkTheme', 'value': isDark.toString()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<bool> loadThemeMode() async {
    final db = await database;
    final result = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['isDarkTheme'],
    );

    if (result.isEmpty) return false;
    return result.first['value'] == 'true';
  }

  static Future<double> getTotalProgress(String habitId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT SUM(value) as total
      FROM progress
      WHERE habit_id = ?
    ''', [habitId]);
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  static Future<List<Map<String, dynamic>>> getHabitStats(String habitId) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT 
        date,
        value,
        (SELECT goal_value FROM habits WHERE id = ?) as goal
      FROM progress
      WHERE habit_id = ?
      ORDER BY date DESC
      LIMIT 30
    ''', [habitId, habitId]);
  }

  static Future<int> getStreakDays(String habitId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT date, value
      FROM progress
      WHERE habit_id = ?
      ORDER BY date DESC
      LIMIT 365
    ''', [habitId]);

    if (result.isEmpty) return 0;

    int streak = 0;
    DateTime? lastDate;

    for (var row in result) {
      final dateStr = row['date'] as String;
      final date = DateTime.parse(dateStr);

      if (lastDate == null) {
        streak = 1;
        lastDate = date;
      } else {
        final difference = lastDate.difference(date).inDays;
        if (difference == 1) {
          streak++;
          lastDate = date;
        } else {
          break;
        }
      }
    }
    return streak;
  }

  static Future<void> clearAllData() async {
    final db = await database;
    await db.delete('habits');
    await db.delete('progress');
    await db.delete('users');
    await db.delete('settings');
  }

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
