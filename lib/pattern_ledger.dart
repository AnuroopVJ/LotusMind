import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PatternLedgerPage extends StatefulWidget {
  const PatternLedgerPage({super.key});

  @override
  State<PatternLedgerPage> createState() => _PatternLedgerPageState();
}

class _PatternLedgerPageState extends State<PatternLedgerPage> {
  List<Map<String, dynamic>> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('local_reflections');
      if (raw != null) {
        final list = jsonDecode(raw) as List;
        _entries = list.map((e) => e as Map<String, dynamic>).toList();
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    int totalMood = 0;
    for (final e in _entries) {
      totalMood += (e['mood'] as num).toInt();
    }
    final avgMood = _entries.isNotEmpty ? (totalMood / _entries.length).toStringAsFixed(1) : 'N/A';

    return Scaffold(
      appBar: AppBar(title: const Text('Pattern Ledger & Mood Trends'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Behavioral & Mood Ledger', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Text('Total Journal Entries: ${_entries.length}'),
                        const SizedBox(height: 4),
                        Text('Average Mood Score: $avgMood / 5.0'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Coping & Action Suggestions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.lightbulb_outline),
                    title: Text('Maintain Consistent Breaks'),
                    subtitle: Text('When stress levels rise, practice the 25-minute Pomodoro focus technique followed by a 5-minute breather.'),
                  ),
                ),
                const SizedBox(height: 8),
                const Card(
                  child: ListTile(
                    leading: Icon(Icons.nightlight_outlined),
                    title: Text('Prioritize Rest & Sleep'),
                    subtitle: Text('Consistent sleep schedules significantly improve cognitive retention and emotional resilience.'),
                  ),
                ),
                const SizedBox(height: 20),
                const Text('Recent Reflection History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ..._entries.map((e) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(child: Text('${e['mood']}')),
                        title: Text(e['title'] ?? 'Reflection', style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(e['body'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: Text(e['created_at'] != null ? e['created_at'].toString().substring(0, 10) : ''),
                      ),
                    )),
              ],
            ),
    );
  }
}
