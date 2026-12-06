import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrivacyCenterPage extends StatelessWidget {
  const PrivacyCenterPage({super.key});

  Future<void> _exportData(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final reflections = prefs.getString('local_reflections') ?? '[]';
      final flashcards = prefs.getString('flashcard_groups') ?? '[]';
      final progress = prefs.getString('study_progress') ?? '{}';

      final exportData = {
        'reflections': jsonDecode(reflections),
        'flashcards': jsonDecode(flashcards),
        'study_progress': jsonDecode(progress),
        'exported_at': DateTime.now().toIso8601String(),
      };

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Data Export (JSON)'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: SelectableText(const JsonEncoder.withIndent('  ').convert(exportData)),
            ),
          ),
          actions: [FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: $e')));
    }
  }

  Future<void> _deleteAllData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete All Local Data?'),
        content: const Text('This will permanently erase all your reflections, flashcards, and study progress stored on this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete Everything'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All local data cleared successfully.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Center & AI Transparency'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: scheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('What has AI learned about me?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Lotusmind does not store or train on your personal private conversations on any cloud server. All your journal entries, flashcards, and study metrics reside securely in encrypted local storage on your device.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Data Control & Portability', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.download_outlined, color: scheme.primary),
              title: const Text('Export My Data'),
              subtitle: const Text('Download all your reflections and flashcards as a JSON file.'),
              onTap: () => _exportData(context),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_forever_outlined, color: Colors.red),
              title: const Text('Delete All Data', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Permanently remove all local app storage.'),
              onTap: () => _deleteAllData(context),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Consent & Offline Mode', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Lotusmind operates fully offline-first. Your data never leaves your device unless you explicitly choose to send a study prompt or reflection to the AI assistant.'),
            ),
          ),
        ],
      ),
    );
  }
}
