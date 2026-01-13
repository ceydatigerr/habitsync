import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import '../models.dart';

class ExcelHelper {
  static Future<String> exportToExcel(
      List<Habit> habits,
      Map<String, String> userData,
      ) async {
    var excel = Excel.createExcel();

    Sheet habitsSheet = excel['Habits'];
    habitsSheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Name'),
      TextCellValue('Emoji'),
      TextCellValue('Color'),
      TextCellValue('Goal Value'),
      TextCellValue('Unit'),
      TextCellValue('Days'),
      TextCellValue('Created At'),
      TextCellValue('Archived At'),
    ]);

    for (var habit in habits) {
      habitsSheet.appendRow([
        TextCellValue(habit.id),
        TextCellValue(habit.name),
        TextCellValue(habit.emoji),
        TextCellValue(habit.color),
        DoubleCellValue(habit.goalValue),
        TextCellValue(habit.unit.name),
        TextCellValue(habit.days.join(', ')),
        TextCellValue(habit.createdAt.toIso8601String()),
        TextCellValue(habit.archivedAt?.toIso8601String() ?? ''),
      ]);
    }

    Sheet progressSheet = excel['Progress'];
    progressSheet.appendRow([
      TextCellValue('Habit ID'),
      TextCellValue('Habit Name'),
      TextCellValue('Date'),
      TextCellValue('Value'),
      TextCellValue('Goal'),
      TextCellValue('Percentage'),
    ]);

    for (var habit in habits) {
      for (var entry in habit.history.entries) {
        final percentage = (entry.value / habit.goalValue * 100).toStringAsFixed(1);
        progressSheet.appendRow([
          TextCellValue(habit.id),
          TextCellValue(habit.name),
          TextCellValue(entry.key),
          DoubleCellValue(entry.value),
          DoubleCellValue(habit.goalValue),
          TextCellValue('$percentage%'),
        ]);
      }
    }

    Sheet userSheet = excel['User Info'];
    userSheet.appendRow([
      TextCellValue('Field'),
      TextCellValue('Value'),
    ]);
    userSheet.appendRow([
      TextCellValue('Name'),
      TextCellValue(userData['name'] ?? 'Unknown'),
    ]);
    userSheet.appendRow([
      TextCellValue('Email'),
      TextCellValue(userData['email'] ?? 'Unknown'),
    ]);
    userSheet.appendRow([
      TextCellValue('Export Date'),
      TextCellValue(DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now())),
    ]);

    Sheet statsSheet = excel['Statistics'];
    statsSheet.appendRow([
      TextCellValue('Habit Name'),
      TextCellValue('Total Days Tracked'),
      TextCellValue('Total Progress'),
      TextCellValue('Average Daily'),
    ]);

    for (var habit in habits) {
      final totalDays = habit.history.length;
      final totalProgress = habit.history.values.fold(0.0, (a, b) => a + b);
      final avgDaily = totalDays > 0 ? totalProgress / totalDays : 0;

      statsSheet.appendRow([
        TextCellValue(habit.name),
        IntCellValue(totalDays),
        DoubleCellValue(totalProgress),
        DoubleCellValue(double.parse(avgDaily.toStringAsFixed(2))),
      ]);
    }

    final appDir = await getApplicationDocumentsDirectory();
    final tempExportsPath = '${appDir.path}/exports';
    final tempDirectory = Directory(tempExportsPath);

    if (!await tempDirectory.exists()) {
      await tempDirectory.create(recursive: true);
    }

    final fileName = 'HabitSync_Data.xlsx';
    final tempFilePath = '${tempDirectory.path}/$fileName';

    File(tempFilePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);

    if (kDebugMode && (Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
      try {
        final projectExportsPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports';
        final projectDirectory = Directory(projectExportsPath);

        if (!await projectDirectory.exists()) {
          await projectDirectory.create(recursive: true);
        }

        final projectFilePath = '$projectExportsPath/$fileName';
        await File(tempFilePath).copy(projectFilePath);
        return projectFilePath;
      } catch (e) {

      }
    }

    return tempFilePath;
  }

  static Future<List<Habit>> importFromExcel(String filePath) async {
    var bytes = File(filePath).readAsBytesSync();
    var excel = Excel.decodeBytes(bytes);

    List<Habit> habits = [];
    Map<String, Habit> habitMap = {};

    if (!excel.tables.containsKey('Habits')) {
      throw Exception('Excel file does not contain Habits sheet');
    }

    var habitsSheet = excel['Habits'];
    for (var i = 1; i < habitsSheet.rows.length; i++) {
      var row = habitsSheet.rows[i];

      if (row.isEmpty || row[0]?.value == null) continue;


      DateTime createdAt = DateTime.now();
      if (row.length > 7 && row[7]?.value != null) {
        createdAt = DateTime.tryParse(row[7]!.value.toString()) ?? DateTime.now();
      }

      DateTime? archivedAt;
      if (row.length > 8 && row[8]?.value != null) {
        final val = row[8]!.value.toString();
        if (val.isNotEmpty) {
          archivedAt = DateTime.tryParse(val);
        }
      }

      var habit = Habit(
        id: row[0]?.value.toString() ?? '',
        name: row[1]?.value.toString() ?? '',
        emoji: row[2]?.value.toString() ?? '📝',
        color: row[3]?.value.toString() ?? '#06b6d4',
        goalValue: _parseDouble(row[4]?.value.toString()) ?? 1.0,
        unit: _parseUnit(row[5]?.value.toString()),
        days: (row[6]?.value.toString() ?? '').split(', ').where((s) => s.isNotEmpty).toList(),
        createdAt: createdAt,
        archivedAt: archivedAt,
        history: {},
      );

      habitMap[habit.id] = habit;
      habits.add(habit);
    }

    if (excel.tables.containsKey('Progress')) {
      var progressSheet = excel['Progress'];
      for (var i = 1; i < progressSheet.rows.length; i++) {
        var row = progressSheet.rows[i];

        if (row.isEmpty || row[0]?.value == null) continue;

        var habitId = row[0]?.value.toString() ?? '';
        var date = row[2]?.value.toString() ?? '';
        var value = _parseDouble(row[3]?.value.toString()) ?? 0.0;

        if (habitMap.containsKey(habitId)) {
          habitMap[habitId]!.history[date] = value;
        }
      }
    }

    return habits;
  }

  static double? _parseDouble(String? value) {
    if (value == null) return null;
    return double.tryParse(value);
  }

  static HabitUnit _parseUnit(String? value) {
    if (value == null) return HabitUnit.liters;

    try {
      return HabitUnit.values.firstWhere(
            (e) => e.name.toLowerCase() == value.toLowerCase(),
        orElse: () => HabitUnit.liters,
      );
    } catch (e) {
      return HabitUnit.liters;
    }
  }

  static Future<String> exportStatsOnly(List<Habit> habits) async {
    var excel = Excel.createExcel();
    Sheet statsSheet = excel['Statistics'];

    statsSheet.appendRow([
      TextCellValue('Habit Name'),
      TextCellValue('Emoji'),
      TextCellValue('Goal'),
      TextCellValue('Unit'),
      TextCellValue('Days Tracked'),
      TextCellValue('Total Progress'),
      TextCellValue('Average'),
      TextCellValue('Success Rate'),
    ]);

    for (var habit in habits) {
      final totalDays = habit.history.length;
      final totalProgress = habit.history.values.fold(0.0, (a, b) => a + b);
      final avgDaily = totalDays > 0 ? totalProgress / totalDays : 0;
      final successRate = totalDays > 0
          ? (habit.history.values.where((v) => v >= habit.goalValue).length /
          totalDays *
          100)
          : 0;

      statsSheet.appendRow([
        TextCellValue(habit.name),
        TextCellValue(habit.emoji),
        DoubleCellValue(habit.goalValue),
        TextCellValue(habit.unit.name),
        IntCellValue(totalDays),
        DoubleCellValue(double.parse(totalProgress.toStringAsFixed(2))),
        DoubleCellValue(double.parse(avgDaily.toStringAsFixed(2))),
        TextCellValue('${successRate.toStringAsFixed(1)}%'),
      ]);
    }

    String exportsPath;
    if (kDebugMode) {
      exportsPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports';
    } else if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
      exportsPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports';
    } else {
      final appDir = await getApplicationDocumentsDirectory();
      exportsPath = '${appDir.path}/exports';
    }

    final directory = Directory(exportsPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }

    final fileName = 'HabitSync_Stats.xlsx';
    final filePath = '${directory.path}/$fileName';

    File(filePath)
      ..createSync(recursive: true)
      ..writeAsBytesSync(excel.encode()!);
    return filePath;
  }

  static Future<void> deleteBackupFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {

    }
  }

  static Future<List<String>> listBackupFiles() async {
    try {
      String exportsPath;
      if (kDebugMode) {
        exportsPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports';
      } else if (Platform.isMacOS || Platform.isWindows || Platform.isLinux) {
        exportsPath = '/Users/ulasgoksu/Desktop/HabitSync/lib/database/exports';
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        exportsPath = '${appDir.path}/exports';
      }

      final dir = Directory(exportsPath);
      if (!await dir.exists()) {
        return [];
      }

      final files = await dir.list().toList();

      final backupFiles = files
          .where((file) =>
      file.path.endsWith('.xlsx') &&
          file.path.contains('HabitSync_Backup'))
          .map((file) => file.path)
          .toList();
      return backupFiles;
    } catch (e) {
      return [];
    }
  }
}