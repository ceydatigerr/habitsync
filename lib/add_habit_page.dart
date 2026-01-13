import 'package:flutter/material.dart';
import 'models.dart';

class AddHabitView extends StatefulWidget {
  const AddHabitView({super.key});

  @override
  State<AddHabitView> createState() => _AddHabitViewState();
}

class _AddHabitViewState extends State<AddHabitView> {
  final _nameController = TextEditingController();
  final _goalController = TextEditingController(text: '1');
  String _emoji = '😊';
  List<String> _selectedDays = [];
  HabitUnit _unit = HabitUnit.amount;

  final List<String> _colors = [
    '#fbbf24', '#fde68a', '#f87171', '#f472b6', '#fbcfe8', '#a855f7',
    '#818cf8', '#a5b4fc', '#7dd3fc', '#2dd4bf', '#34d399', '#94a3b8'
  ];
  late String _selectedColor;

  final List<String> _allDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  final List<String> _dayChars = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  void initState() {
    super.initState();
    _selectedColor = _colors[0];
  }

  void _toggleDay(String day) {
    setState(() {
      _selectedDays.contains(day) ? _selectedDays.remove(day) : _selectedDays.add(day);
    });
  }

  void _handleAllWeek() {
    setState(() {
      _selectedDays.length == 7 ? _selectedDays = [] : _selectedDays = List.from(_allDays);
    });
  }

  void _submit() {
    if (_nameController.text.isEmpty || _selectedDays.isEmpty) return;

    final newHabit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      emoji: _emoji,
      color: _selectedColor,
      goalValue: double.tryParse(_goalController.text) ?? 1.0,
      unit: _unit,
      days: _selectedDays,
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, newHabit);
  }

  Widget _buildDayButton(int i, bool isDark) {
    bool isSelected = _selectedDays.contains(_allDays[i]);
    return GestureDetector(
      onTap: () => _toggleDay(_allDays[i]),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : (isDark ? Colors.grey[800] : Colors.grey[100]),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          _dayChars[i],
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.primaryColor;
    final cardColor = theme.cardColor;

    Color themeColor = Color(int.parse(_selectedColor.replaceFirst('#', '0xff')));
    bool isNoneSelected = _selectedDays.isEmpty;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('New Habit', style: TextStyle(fontWeight: FontWeight.bold, color: textColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("PREVIEW", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(color: themeColor.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 56, height: 56,
                    decoration: BoxDecoration(color: Colors.white70, borderRadius: BorderRadius.circular(16)),
                    alignment: Alignment.center,
                    child: Text(_emoji, style: const TextStyle(fontSize: 30)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_nameController.text.isEmpty ? 'Habit Name' : _nameController.text,
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(isNoneSelected ? 'Pick Days' : (_selectedDays.length == 7 ? 'Every Day' : '${_selectedDays.length} days/week'),
                            style: const TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(40)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("HABIT NAME", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  TextField(
                    controller: _nameController,
                    onChanged: (v) => setState(() {}),
                    decoration: const InputDecoration(hintText: "e.g. Read 20 Pages", border: InputBorder.none, hintStyle: TextStyle(color: Colors.grey)),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: textColor),
                  ),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        children: [
                          const Text("EMOJI", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () {
                              final emojis = ['😊', '💧', '💪', '📚', '🍎', '🧘', '🏃', '💤', '🎼', '🏋️', '🎣', '⛷️', '🩰', '⌛'];
                              setState(() => _emoji = emojis[(emojis.indexOf(_emoji) + 1) % emojis.length]);
                            },
                            child: Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(color: isDark ? Colors.grey[800] : Colors.grey[100], borderRadius: BorderRadius.circular(20)),
                              alignment: Alignment.center,
                              child: Text(_emoji, style: const TextStyle(fontSize: 32)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("REPEAT", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [0, 1, 2, 3].map((i) => _buildDayButton(i, isDark)).toList(),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildDayButton(4, isDark),
                                _buildDayButton(5, isDark),
                                _buildDayButton(6, isDark),
                                GestureDetector(
                                  onTap: _handleAllWeek,
                                  child: Container(
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      color: _selectedDays.length == 7 ? Colors.green : (isDark ? Colors.grey[800] : Colors.grey[100]),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    alignment: Alignment.center,
                                    child: const Text("ALL", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("GOAL", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                            TextField(
                              controller: _goalController,
                              keyboardType: TextInputType.number,
                              style: TextStyle(color: textColor),
                              decoration: const InputDecoration(
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(vertical: 8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("UNIT", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                            DropdownButtonHideUnderline(
                              child: Container(
                                decoration: const BoxDecoration(
                                  border: Border(bottom: BorderSide(color: Colors.black45, width: 0.5)),
                                ),
                                child: DropdownButton<HabitUnit>(
                                  value: _unit,
                                  isExpanded: true,
                                  isDense: true,
                                  dropdownColor: cardColor,
                                  style: TextStyle(color: textColor, fontSize: 16),
                                  onChanged: (v) => setState(() => _unit = v!),
                                  items: HabitUnit.values.map((u) {
                                    String displayText = u.name[0].toUpperCase() + u.name.substring(1);
                                    return DropdownMenuItem(value: u, child: Text(displayText));
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text("CHOOSE COLOR", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 16,
                    children: _colors.map((c) {
                      bool isSelected = _selectedColor == c;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedColor = c),
                        child: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: Color(int.parse(c.replaceFirst('#', '0xff'))),
                            shape: BoxShape.circle,
                            border: isSelected ? Border.all(color: textColor, width: 2.5) : null,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_nameController.text.isEmpty || isNoneSelected) ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                ),
                child: const Text("Create Habit", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}