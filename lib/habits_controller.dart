import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'models.dart';
import 'database/sql_helper.dart';
import 'database/excel_helper.dart';

class HabitController extends ChangeNotifier {
  HabitController() {
    loadUserData();
    loadHabitsFromDb();
    loadThemeData();
  }

  String _userName = 'username';
  String _email = 'username@example.com';
  String _password = 'password123';
  bool _isDarkTheme = false;

  String get userName => _userName;
  String get email => _email;
  String get password => _password;
  bool get isDarkTheme => _isDarkTheme;

  final List<Habit> _habits = [];
  List<Habit> get habits => _habits;


  void loadUserData() async {
    final userData = await SqlHelper.loadUser();
    _userName = userData['name'] ?? 'Toprak';
    _email = userData['email'] ?? 'toprak@example.com';
    _password = userData['password'] ?? 'password123';
    notifyListeners();
  }

  Future<void> updateProfile(String name, String email, String password) async {
    _userName = name;
    _email = email;
    _password = password;
    await SqlHelper.saveUser(name: name, email: email, password: password);
    notifyListeners();
  }


  void loadThemeData() async {
    _isDarkTheme = await SqlHelper.loadThemeMode();
    notifyListeners();
  }

  Future<void> toggleTheme(bool isDark) async {
    _isDarkTheme = isDark;
    await SqlHelper.saveThemeMode(isDark);
    notifyListeners();
  }


  void loadHabitsFromDb() async {
    final loaded = await SqlHelper.loadHabits();
    _habits
      ..clear()
      ..addAll(loaded);

    if (_habits.isEmpty) {

      bool importedFromExcel = await _tryImportFromProjectExcel();

      if (!importedFromExcel) {

        final defaultHabit = Habit(
          id: '1',
          name: 'Drink Water',
          emoji: '💧',
          color: '#06b6d4',
          goalValue: 2.5,
          unit: HabitUnit.liters,
          days: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'],
          createdAt: DateTime.now(),
          history: {},
        );
        await addHabit(defaultHabit);
      }
    }


    _autoExportToExcel();

    notifyListeners();
  }


  Future<bool> _tryImportFromProjectExcel() async {
    try {
      String excelPath;
      File? excelFile;

      if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
        excelPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports/HabitSync_Data.xlsx';
        excelFile = File(excelPath);
      } else {
        try {
          final ByteData data = await rootBundle.load('assets/HabitSync_Data.xlsx');
          final appDir = await getApplicationDocumentsDirectory();
          excelPath = '${appDir.path}/HabitSync_Data.xlsx';
          excelFile = File(excelPath);
          await excelFile.writeAsBytes(data.buffer.asUint8List());
        } catch (e) {
          return false;
        }
      }

      if (await excelFile.exists()) {
        final imported = await ExcelHelper.importFromExcel(excelPath);

        if (imported.isNotEmpty) {
          _habits
            ..clear()
            ..addAll(imported);
          await saveHabitsToDb();
          return true;
        }
      }
    } catch (e) {
      return false;
    }
    return false;
  }


  void _autoExportToExcel() async {
    try {
      if (_habits.isEmpty) return;
      await ExcelHelper.exportToExcel(_habits, {
        'name': _userName,
        'email': _email,
      });
    } catch (e) {

    }
  }

  Future<void> saveHabitsToDb() async {
    await SqlHelper.saveHabits(_habits);
  }

  Future<void> addHabit(Habit habit) async {
    _habits.add(habit);
    await SqlHelper.saveHabit(habit);
    _autoExportToExcel();
    notifyListeners();
  }

  Future<void> updateProgress(String id, double newValue, String dateStr) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final goal = _habits[index].goalValue;
    final clampedValue = newValue.clamp(0.0, goal);
    _habits[index].history[dateStr] = clampedValue;

    await SqlHelper.saveHabit(_habits[index]);
    _autoExportToExcel();
    notifyListeners();
  }


  Future<void> deleteHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final oldHabit = _habits[index];


    final archivedHabit = Habit(
      id: oldHabit.id,
      name: oldHabit.name,
      emoji: oldHabit.emoji,
      color: oldHabit.color,
      goalValue: oldHabit.goalValue,
      unit: oldHabit.unit,
      days: oldHabit.days,
      createdAt: oldHabit.createdAt,
      archivedAt: DateTime.now(),
      history: oldHabit.history,
    );


    _habits[index] = archivedHabit;


    await SqlHelper.saveHabit(archivedHabit);

    _autoExportToExcel();
    notifyListeners();
  }


  Future<String> exportBackup() async {
    final filePath = await ExcelHelper.exportToExcel(_habits, {
      'name': _userName,
      'email': _email,
    });
    return filePath;
  }

  Future<String> exportStats() async {
    final filePath = await ExcelHelper.exportStatsOnly(_habits);
    return filePath;
  }

  Future<void> importBackup(String filePath) async {
    final imported = await ExcelHelper.importFromExcel(filePath);
    _habits
      ..clear()
      ..addAll(imported);
    await saveHabitsToDb();
    _autoExportToExcel();
    notifyListeners();
  }


  Future<double> getTotalProgress(String habitId) async {
    return await SqlHelper.getTotalProgress(habitId);
  }

  Future<List<Map<String, dynamic>>> getHabitStats(String habitId) async {
    return await SqlHelper.getHabitStats(habitId);
  }

  Future<int> getStreakDays(String habitId) async {
    return await SqlHelper.getStreakDays(habitId);
  }
}
