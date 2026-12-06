import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppBlockerPage extends StatefulWidget {
  const AppBlockerPage({super.key});

  @override
  State<AppBlockerPage> createState() => _AppBlockerPageState();
}

class _AppBlockerPageState extends State<AppBlockerPage> {
  final Map<String, bool> _blockedApps = {
    'WhatsApp': true,
    'Discord': true,
    'YouTube': true,
    'Instagram': true,
    'Netflix': false,
    'TikTok': false,
  };
  bool _focusModeActive = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _focusModeActive = prefs.getBool('focus_mode_active') ?? false;
      for (final key in _blockedApps.keys) {
        _blockedApps[key] = prefs.getBool('block_$key') ?? _blockedApps[key]!;
      }
      _loading = false;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('focus_mode_active', _focusModeActive);
    for (final entry in _blockedApps.entries) {
      await prefs.setBool('block_${entry.key}', entry.value);
    }
  }

  void _addCustomApp() async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add App to Block List'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'App Name (e.g. Twitter)'),
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Add')),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      setState(() {
        _blockedApps[name] = true;
      });
      await _saveSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Focus & App Blocker'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SwitchListTile(
                  title: const Text('Enable Focus Block Mode', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(_focusModeActive ? 'Distraction apps are currently blocked' : 'Tap to start blocking distractions'),
                  value: _focusModeActive,
                  onChanged: (v) {
                    setState(() => _focusModeActive = v);
                    _saveSettings();
                  },
                ),
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Distraction Block List', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton.icon(
                      onPressed: _addCustomApp,
                      icon: const Icon(Icons.add),
                      label: const Text('Add App'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Customize which apps are restricted during your study sessions.', style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                ..._blockedApps.entries.map((entry) => Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      child: SwitchListTile(
                        title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(entry.value ? 'Blocked' : 'Allowed'),
                        value: entry.value,
                        onChanged: (v) {
                          setState(() {
                            _blockedApps[entry.key] = v;
                          });
                          _saveSettings();
                        },
                      ),
                    )),
                if (_focusModeActive) ...[
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lock_outline, color: scheme.primary),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text('Focus mode is active! Notifications and restricted apps are silenced.'),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
