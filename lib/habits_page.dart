import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'habits_controller.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context);
    final habits = controller.habits;
    final theme = Theme.of(context);
    final textColor = theme.primaryColor;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text(
              "Habits",
              style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: textColor),
            ),
            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: const BoxDecoration(color: Color(0xFFE5E7EB), shape: BoxShape.circle),
                    child: const Icon(Icons.person, size: 50, color: Color(0xFF9CA3AF)),
                  ),
                  const SizedBox(width: 24),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        controller.userName,
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: textColor),
                      ),
                      const Text(
                        "Keep going!",
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 48),
            const Text(
              "All Habits",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            if (habits.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text("You haven't added any habits yet.", style: TextStyle(color: Colors.grey, fontSize: 18)),
                ),
              )
            else
              ...habits.map((habit) => _buildHabitItem(context, habit, controller)),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitItem(BuildContext context, Habit habit, HabitController controller) {
    String todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    double currentValue = habit.history[todayStr] ?? 0.0;

    Color habitColor;
    try {
      habitColor = Color(int.parse(habit.color.replaceFirst('#', 'FF'), radix: 16));
    } catch (e) {
      habitColor = Colors.blue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: habitColor,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: habitColor.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle
                ),
                alignment: Alignment.center,
                child: Text(habit.emoji, style: const TextStyle(fontSize: 28)),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(habit.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text("Today: ${currentValue.toStringAsFixed(1)} / ${habit.goalValue} ${habit.unit.name}",
                      style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ],
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, habit.id, controller),
            icon: const Icon(Icons.delete_outline, color: Colors.white, size: 28),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, String id, HabitController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Habit"),
        content: const Text("Are you sure you want to delete this habit?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              controller.deleteHabit(id);
              Navigator.pop(context);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}