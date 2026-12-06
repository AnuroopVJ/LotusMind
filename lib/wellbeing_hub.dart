import 'package:flutter/material.dart';

class WellbeingHubPage extends StatelessWidget {
  const WellbeingHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Human Support & Safety Hub'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.support_agent, color: scheme.error, size: 28),
                      const SizedBox(width: 12),
                      const Text(
                        '24/7 Crisis Support & Helplines',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('If you are experiencing severe distress, overwhelming anxiety, or a mental health crisis, professional help is available immediately and confidentially:'),
                  const SizedBox(height: 12),
                  const Text('• Tele-MANAS: 14416 (24/7 Toll-Free Government Helpline)\n• KIRAN Mental Health Helpline: 1800-599-0019\n• Vandrevala Foundation: 9999 666 555', style: TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Professional & External Support', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.school_outlined, color: scheme.primary),
              title: const Text('School / College Counselor'),
              subtitle: const Text('Reach out to your campus guidance counselor or mental health professional.'),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.medical_services_outlined, color: scheme.primary),
              title: const Text('Local Healthcare Provider'),
              subtitle: const Text('Consult a licensed clinical psychologist or family physician for personalized guidance.'),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Offline Safety Resources', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Lotusmind stores your reflections and study data locally on your device with complete privacy. Even without internet connection, crisis helplines and offline self-care grounding exercises remain fully available.'),
            ),
          ),
        ],
      ),
    );
  }
}
