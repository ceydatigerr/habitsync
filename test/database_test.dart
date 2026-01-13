import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habitsync/database/sql_helper.dart';
import 'package:habitsync/models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    await SqlHelper.closeDatabase();
  });

  group('SQLite Database Tests', () {
    test('Habit kaydetme ve yükleme', () async {
      await SqlHelper.clearAllData();

      final testHabit = Habit(
        id: 'test-1',
        name: 'Test Habit',
        emoji: '🧪',
        color: '#FF0000',
        goalValue: 5.0,
        unit: HabitUnit.amount,
        days: ['Monday', 'Tuesday'],
        createdAt: DateTime.now(),
        history: {'2026-01-11': 2.5},
      );

      await SqlHelper.saveHabit(testHabit);

      final loaded = await SqlHelper.loadHabits();

      expect(loaded.length, 1);
      expect(loaded[0].id, 'test-1');
      expect(loaded[0].name, 'Test Habit');
      expect(loaded[0].emoji, '🧪');
      expect(loaded[0].goalValue, 5.0);
      expect(loaded[0].unit, HabitUnit.amount);
      expect(loaded[0].history['2026-01-11'], 2.5);
    });

    test('Kullanıcı bilgilerini kaydetme ve yükleme', () async {
      await SqlHelper.saveUser(
        name: 'Test User',
        email: 'test@test.com',
        password: 'test123',
      );

      final user = await SqlHelper.loadUser();

      expect(user['name'], 'Test User');
      expect(user['email'], 'test@test.com');
      expect(user['password'], 'test123');
    });

    test('Tema modu kaydetme ve yükleme', () async {
      await SqlHelper.saveThemeMode(true);
      expect(await SqlHelper.loadThemeMode(), true);

      await SqlHelper.saveThemeMode(false);
      expect(await SqlHelper.loadThemeMode(), false);
    });

    test('Birden fazla habit kaydetme', () async {
      await SqlHelper.clearAllData();

      final habits = [
        Habit(
          id: '1',
          name: 'Water',
          emoji: '💧',
          color: '#0000FF',
          goalValue: 2.5,
          unit: HabitUnit.liters,
          days: ['Monday', 'Tuesday', 'Wednesday'],
          createdAt: DateTime.now(),
          history: {'2026-01-11': 1.5},
        ),
        Habit(
          id: '2',
          name: 'Reading',
          emoji: '📚',
          color: '#00FF00',
          goalValue: 30.0,
          unit: HabitUnit.pages,
          days: ['Thursday', 'Friday'],
          createdAt: DateTime.now(),
          history: {'2026-01-11': 15.0},
        ),
      ];

      await SqlHelper.saveHabits(habits);
      final loaded = await SqlHelper.loadHabits();

      expect(loaded.length, 2);
      expect(loaded[0].name, 'Water');
      expect(loaded[1].name, 'Reading');
      expect(loaded[0].history['2026-01-11'], 1.5);
      expect(loaded[1].history['2026-01-11'], 15.0);
    });

    test('Habit silme (CASCADE test)', () async {
      await SqlHelper.clearAllData();

      final habit = Habit(
        id: 'delete-test',
        name: 'To Delete',
        emoji: '❌',
        color: '#FF0000',
        goalValue: 10.0,
        unit: HabitUnit.amount,
        days: ['Monday'],
        createdAt: DateTime.now(),
        history: {'2026-01-11': 5.0},
      );

      await SqlHelper.saveHabit(habit);

      var loaded = await SqlHelper.loadHabits();
      expect(loaded.length, 1);

      await SqlHelper.deleteHabit('delete-test');

      loaded = await SqlHelper.loadHabits();
      expect(loaded.length, 0);
    });

    test('SQL Analytics - Total Progress', () async {
      await SqlHelper.clearAllData();

      final habit = Habit(
        id: 'analytics-test',
        name: 'Analytics',
        emoji: '📊',
        color: '#FF00FF',
        goalValue: 10.0,
        unit: HabitUnit.amount,
        days: ['Monday'],
        createdAt: DateTime.now(),
        history: {
          '2026-01-09': 5.0,
          '2026-01-10': 7.0,
          '2026-01-11': 3.0,
        },
      );

      await SqlHelper.saveHabit(habit);

      final totalProgress = await SqlHelper.getTotalProgress('analytics-test');
      expect(totalProgress, 15.0);
    });
  });
}
