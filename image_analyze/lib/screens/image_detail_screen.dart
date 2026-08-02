import 'package:flutter/material.dart';
import 'package:image_analyze/model/image_model.dart';

class ImageDetailScreen extends StatelessWidget {
  final MediaItem mediaItem;
  final List<String> detectedObjects;

  const ImageDetailScreen({
    Key? key,
    required this.mediaItem,
    required this.detectedObjects,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Asset #${mediaItem.id} Analysis',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          // Upper Visual Space with pointing pointer overlays
          Expanded(
            flex: 3,
            child: Center(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    mediaItem.imageUrl.endsWith('.mp4')
                        ? Center(
                            child: Text(
                              'Video Asset Stream Preview',
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : Image.network(
                            mediaItem.imageUrl,
                            fit: BoxFit.contain,
                          ),
                    // Floating pointer tags pointing outward
                    ..._buildFloatingPointers(detectedObjects),
                  ],
                ),
              ),
            ),
          ),

          // Bottom Object Breakdown Sheet Panel
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Identified Objects & Entities',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: detectedObjects.length,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: EdgeInsets.only(bottom: 8),
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.navigation,
                                size: 14,
                                color: Colors.blue,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  detectedObjects[index],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Generates callout arrows pointing at the elements across the visual canvas
  List<Widget> _buildFloatingPointers(List<String> objects) {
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
}
