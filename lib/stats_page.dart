import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import 'habits_controller.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  String selectedRange = 'Week';
  final List<String> ranges = ['Week', 'Month', '3 Months', '6 Months', 'Year'];

  String _getDateStr(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

  DateTime _getStartDate(String range) {
    final now = DateTime.now();
    switch (range) {
      case 'Week': return now.subtract(const Duration(days: 7));
      case 'Month': return now.subtract(const Duration(days: 30));
      case '3 Months': return now.subtract(const Duration(days: 90));
      case '6 Months': return now.subtract(const Duration(days: 180));
      case 'Year': return now.subtract(const Duration(days: 365));
      default: return now.subtract(const Duration(days: 7));
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HabitController>(context);
    final theme = Theme.of(context);
    final textColor = theme.primaryColor;
    final cardColor = theme.cardColor;

    List<Habit> habits = controller.habits;

    double totalPercentage = 0;
    int daysCounted = 0;
    DateTime start = _getStartDate(selectedRange);
    DateTime end = DateTime.now();
    int daysInInterval = end.difference(start).inDays;

    for (int i = 0; i <= daysInInterval; i++) {
      DateTime date = start.add(Duration(days: i));
      String dateStr = _getDateStr(date);
      String dayName = DateFormat('EEEE').format(date);
      final scheduledHabits = habits.where((h) => h.days.contains(dayName)).toList();

      if (scheduledHabits.isNotEmpty) {
        double dailySum = 0;
        for (var habit in scheduledHabits) {
          double value = habit.history[dateStr] ?? 0.0;
          double ratio = (habit.goalValue > 0) ? (value / habit.goalValue).clamp(0.0, 1.0) : 0.0;
          dailySum += ratio;
        }
        totalPercentage += (dailySum / scheduledHabits.length);
        daysCounted++;
      }
    }

    double avg = daysCounted > 0 ? (totalPercentage / daysCounted) * 100 : 0.0;

    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (avg >= 85) {
      statusText = "Excellent";
      statusColor = Colors.green;
      statusIcon = Icons.star;
    } else if (avg >= 60) {
      statusText = "Good";
      statusColor = Colors.blue;
      statusIcon = Icons.check_circle;
    } else if (avg >= 30) {
      statusText = "Fair";
      statusColor = Colors.orange;
      statusIcon = Icons.trending_flat;
    } else {
      statusText = "Bad";
      statusColor = Colors.red;
      statusIcon = Icons.warning;
    }

    List<BarChartGroupData> barGroups = [];
    List<String> weekLabels = [];
    DateTime graphStart = DateTime.now().subtract(const Duration(days: 6));

    for (int i = 0; i < 7; i++) {
      DateTime date = graphStart.add(Duration(days: i));
      String dateStr = _getDateStr(date);
      String dayName = DateFormat('EEEE').format(date);

      weekLabels.add(DateFormat('E').format(date)[0]);

      final scheduledHabits = habits.where((h) => h.days.contains(dayName)).toList();
      double dailyAvg = 0;

      if (scheduledHabits.isNotEmpty) {
        double dailySum = 0;
        for (var habit in scheduledHabits) {
          double value = habit.history[dateStr] ?? 0.0;
          double ratio = (habit.goalValue > 0) ? (value / habit.goalValue).clamp(0.0, 1.0) : 0.0;
          dailySum += ratio;
        }
        dailyAvg = (dailySum / scheduledHabits.length) * 100;
      }

      barGroups.add(
          BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: dailyAvg,
                color: dailyAvg > 0 ? statusColor : Colors.grey[300],
                width: 16,
                borderRadius: BorderRadius.circular(6),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: 100,
                  color: theme.brightness == Brightness.dark ? Colors.grey[800] : Colors.grey[100],
                ),
              )
            ],
          )
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text("Stats", style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: textColor)),
            const Text("STATISTICAL OVERVIEW", style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),

            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: ranges.map((r) => Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => selectedRange = r),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selectedRange == r ? Colors.green : Colors.transparent,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      alignment: Alignment.center,
                      child: Text(r, style: TextStyle(color: selectedRange == r ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ),
                )).toList(),
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                _buildStatCard("AVERAGE", "${avg.toInt()}%", Icons.trending_up, Colors.green, cardColor, textColor),
                const SizedBox(width: 16),
                _buildStatCard("STATUS", statusText, statusIcon, statusColor, cardColor, textColor),
              ],
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(40)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Performance", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
                  const Text("Last 7 Days History", style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 40),
                  SizedBox(
                    height: 250,
                    child: BarChart(
                      BarChartData(
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                            show: true,
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      if (value.toInt() >= 0 && value.toInt() < weekLabels.length) {
                                        return SideTitleWidget(
                                          axisSide: meta.axisSide,
                                          space: 4,
                                          child: Text(
                                              weekLabels[value.toInt()],
                                              style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)
                                          ),
                                        );
                                      }
                                      return const SizedBox();
                                    },
                                    reservedSize: 30
                                )
                            )
                        ),
                        barGroups: barGroups,
                        maxY: 100,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, Color bgColor, Color textColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(32)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(value, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor)),
            const SizedBox(height: 5),
            Row(
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 4),
                Text("Tracking", style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }
}