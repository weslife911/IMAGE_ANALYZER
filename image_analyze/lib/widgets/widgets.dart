import 'package:flutter/material.dart';

List<Widget> buildFloatingPointers(List<String> objects) {
  if (objects.isEmpty) return [];

  final List<Alignment> alignments = [
    Alignment(-0.6, -0.6),
    Alignment(0.5, -0.4),
    Alignment(-0.4, 0.3),
    Alignment(0.6, 0.5),
    Alignment(0.0, -0.8),
    Alignment(-0.7, 0.1),
    Alignment(0.7, -0.1),
  ];

  return objects.asMap().entries.map((entry) {
    int idx = entry.key;
    String label = entry.value;
    Alignment alignment = alignments[idx % alignments.length];

    return Align(
      alignment: alignment,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.75),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.blueAccent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.navigation, color: Colors.blueAccent, size: 12),
            SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }).toList();
}
