import 'package:flutter/material.dart';

class MermaidDiagramWidget extends StatelessWidget {
  const MermaidDiagramWidget({super.key, required this.mermaidCode});
  final String mermaidCode;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(8)),
      child: Text(mermaidCode, style: const TextStyle(fontFamily: 'monospace', color: Colors.white)),
    );
  }
}
