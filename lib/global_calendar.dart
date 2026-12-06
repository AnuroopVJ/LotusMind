import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GlobalCalendarPage extends StatefulWidget {
  const GlobalCalendarPage({super.key});

  @override
  State<GlobalCalendarPage> createState() => _GlobalCalendarPageState();
}

class _GlobalCalendarPageState extends State<GlobalCalendarPage> {
  Map<String, int> _progress = {};
  List<Map<String, String>> _scheduledTasks = [];
  bool _loading = true;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawProgress = prefs.getString('study_progress') ?? '{}';
      final map = jsonDecode(rawProgress) as Map<String, dynamic>;

      final rawTasks = prefs.getString('scheduled_tasks') ?? '[]';
      final tasksList = (jsonDecode(rawTasks) as List).map((t) => Map<String, String>.from(t)).toList();

      setState(() {
        _progress = map.map((k, v) => MapEntry(k, (v as num).toInt()));
        _scheduledTasks = tasksList;
      });
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _addTask() async {
    final controller = TextEditingController();
    final task = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Schedule Study Task'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Task Description (e.g. Math Chapter 3 Revision)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Schedule')),
        ],
      ),
    );

    if (task != null && task.isNotEmpty) {
      final dateStr = _selectedDate.toIso8601String().substring(0, 10);
      setState(() {
        _scheduledTasks.add({'date': dateStr, 'task': task});
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('scheduled_tasks', jsonEncode(_scheduledTasks));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateStr = _selectedDate.toIso8601String().substring(0, 10);
    final dayMins = _progress[dateStr] ?? 0;

    int weeklyMins = 0;
    for (int i = 0; i < 7; i++) {
      final d = DateTime.now().subtract(Duration(days: i));
      final key = d.toIso8601String().substring(0, 10);
      weeklyMins += (_progress[key] ?? 0);
    }

    final dayTasks = _scheduledTasks.where((t) => t['date'] == dateStr).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Global Study Calendar & Analytics'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                CalendarDatePicker(
                  initialDate: _selectedDate,
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2030),
                  onDateChanged: (d) => setState(() => _selectedDate = d),
                ),
                const Divider(height: 32),
                Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Progress Breakdown for $dateStr', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Study Time: $dayMins minutes'),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(value: (dayMins / 120).clamp(0.0, 1.0)),
                        const SizedBox(height: 12),
                        const Text('Weekly Progress (Last 7 Days)', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Total Weekly Study Time: $weeklyMins minutes'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Scheduled Tasks for Day', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: _addTask,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Task'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                dayTasks.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('No tasks scheduled for this day.', style: TextStyle(color: Colors.grey)),
                      )
                    : Column(
                        children: dayTasks
                            .map((t) => Card(
                                  child: ListTile(
                                    leading: Icon(Icons.task_alt, color: scheme.primary),
                                    title: Text(t['task'] ?? ''),
                                  ),
                                ))
                            .toList(),
                      ),
              ],
            ),
    );
  }
}
