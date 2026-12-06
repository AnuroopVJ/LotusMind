import 'package:flutter/material.dart';

class SafetyBannerWidget extends StatelessWidget {
  const SafetyBannerWidget({super.key, required this.text});
  final String text;

  bool get _isDistressed {
    final lower = text.toLowerCase();
    return lower.contains('burnout') ||
        lower.contains('overwhelmed') ||
        lower.contains('stressed') ||
        lower.contains('cant sleep') ||
        lower.contains('anxious') ||
        lower.contains('hopeless') ||
        lower.contains('give up') ||
        lower.contains('suicide') ||
        lower.contains('kill myself') ||
        lower.contains('marna hai');
  }

  @override
  Widget build(BuildContext context) {
    if (!_isDistressed) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.error, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.favorite, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 8),
              Text(
                'We noticed you might be feeling overwhelmed',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Take a deep breath. It is okay to step away, take a 10-minute break, or talk to a trusted adult. You are not alone.',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Helpline: Tele-MANAS 14416 (24/7 available)',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
        ],
      ),
    );
  }
}
