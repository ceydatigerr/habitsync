import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'models.dart';
import 'habits_controller.dart';
import 'add_habit_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();
  Habit? _loggingHabit;
  final TextEditingController _amountController = TextEditingController();


  late PageController _weekController;
  final int _initialPage = 5000;

  @override
  void initState() {
    super.initState();
    _weekController = PageController(initialPage: _initialPage);
  }

  @override
  void dispose() {
    _weekController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _getDateStr(DateTime date) => DateFormat('yyyy-MM-dd').format(date);


  bool _isHabitActive(Habit habit, DateTime date) {

    final justDate = DateTime(date.year, date.month, date.day);
    final habitStart = DateTime(habit.createdAt.year, habit.createdAt.month, habit.createdAt.day);


    if (justDate.isBefore(habitStart)) return false;


    if (habit.archivedAt != null) {
      final habitEnd = DateTime(habit.archivedAt!.year, habit.archivedAt!.month, habit.archivedAt!.day);
      if (justDate.isAfter(habitEnd)) return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context);
    final allHabits = controller.habits;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.primaryColor;

    String selectedDateStr = _getDateStr(_selectedDate);
    String selectedDayName = DateFormat('EEEE').format(_selectedDate);


    final habitsForDay = allHabits.where((h) {
      return h.days.contains(selectedDayName) && _isHabitActive(h, _selectedDate);
    }).toList();

    final incompleteHabits = habitsForDay.where((h) => (h.history[selectedDateStr] ?? 0) < h.goalValue).toList();
    final completedHabits = habitsForDay.where((h) => (h.history[selectedDateStr] ?? 0) >= h.goalValue).toList();

    return Stack(
      children: [
        Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: SafeArea(
            child: SingleChildScrollView(

              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(controller, textColor),
                  const SizedBox(height: 24),
                  _buildDatePicker(isDark),
                  const SizedBox(height: 32),
                  _buildHabitSection("My Habits", incompleteHabits, selectedDateStr, textColor),
                  if (completedHabits.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text("Completed", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.grey)),
                    const SizedBox(height: 16),
                    ...completedHabits.map((h) => _buildHabitCard(h, selectedDateStr, true)),
                  ],
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () async {
              final newHabit = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddHabitView()),
              );
              if (newHabit != null && newHabit is Habit) {
                controller.addHabit(newHabit);
              }
            },
            backgroundColor: Colors.green,
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
        if (_loggingHabit != null) _buildLoggingModal(controller, _loggingHabit!, selectedDateStr, theme, textColor),
      ],
    );
  }

  Widget _buildHeader(HabitController controller, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Hello, ${controller.userName}",
          style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, letterSpacing: -1, color: textColor),
        ),
        Text(
          DateFormat('d MMM, EEEE').format(_selectedDate),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildDatePicker(bool isDark) {

    return SizedBox(
      height: 90,
      child: PageView.builder(
        controller: _weekController,
        pageSnapping: true,
        itemBuilder: (context, index) {
          int weekOffset = index - _initialPage;
          DateTime now = DateTime.now();
          DateTime startOfWeek = now
              .subtract(Duration(days: now.weekday - 1))
              .add(Duration(days: weekOffset * 7));

          return Row(
            children: List.generate(7, (i) {
              DateTime d = startOfWeek.add(Duration(days: i));
              bool isSelected = _getDateStr(d) == _getDateStr(_selectedDate);

              Color headerColor = isSelected ? const Color(0xFFD97706) : const Color(0xFFC2410C);
              Color bodyColor = isSelected
                  ? const Color(0xFFFEF3C7)
                  : (isDark ? const Color(0xFF2C2C2C) : const Color(0xFFE5E7EB));
              Color numColor = isSelected
                  ? const Color(0xFF78350F)
                  : (isDark ? Colors.white70 : Colors.black);

              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDate = d),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: bodyColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                            color: headerColor,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                          ),
                          child: Text(
                            DateFormat('EEEE').format(d),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
                            d.day.toString(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: numColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          );
        },
      ),
    );
  }

  Widget _buildHabitSection(String title, List<Habit> habits, String dateStr, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
              child: Text("${habits.length} LEFT", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black)),
            )
          ],
        ),
        const SizedBox(height: 16),
        if (habits.isEmpty)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("No habits scheduled.", style: TextStyle(color: Colors.grey)),
          )
        else
          ...habits.map((h) => _buildHabitCard(h, dateStr, false)),
      ],
    );
  }

  Widget _buildHabitCard(Habit habit, String dateStr, bool isCompleted) {
    double value = habit.history[dateStr] ?? 0.0;
    int percentage = habit.goalValue > 0 ? ((value / habit.goalValue) * 100).round() : 0;
    Color habitColor;
    try {
      habitColor = Color(int.parse(habit.color.replaceFirst('#', '0xff')));
    } catch (e) {
      habitColor = Colors.blue;
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          _loggingHabit = habit;
          _amountController.text = value.toString();
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isCompleted ? habitColor : habitColor.withOpacity(0.9),
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(15)),
                  alignment: Alignment.center,
                  child: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(habit.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
                    Text("${value.toStringAsFixed(1)} / ${habit.goalValue} ${habit.unit.name}",
                        style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                )
              ],
            ),
            Text("%$percentage", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)),
          ],
        ),
      ),
    );
  }

  Widget _buildLoggingModal(HabitController controller, Habit habit, String dateStr, ThemeData theme, Color textColor) {
    return Container(
      color: Colors.black54,
      alignment: Alignment.bottomCenter,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Update ${habit.name}", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: textColor)),
            const SizedBox(height: 20),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.blue),
              decoration: const InputDecoration(border: InputBorder.none),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateProgress(habit.id, habit.goalValue, dateStr);
                      setState(() => _loggingHabit = null);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.all(16)),
                    child: const Text("Complete", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      controller.updateProgress(habit.id, double.tryParse(_amountController.text) ?? 0, dateStr);
                      setState(() => _loggingHabit = null);
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.all(16)),
                    child: const Text("Save", style: TextStyle(color: Colors.white)),
                  ),
                ),
              ],
            ),
            TextButton(onPressed: () => setState(() => _loggingHabit = null), child: const Text("Cancel", style: TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }
}