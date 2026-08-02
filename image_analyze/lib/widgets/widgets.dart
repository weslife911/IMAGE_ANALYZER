import 'package:flutter/material.dart';
import 'package:image_analyze/model/image_model.dart';

Widget buildBoundingBoxOverlay(
  DetectedObject obj,
  double maxWidth,
  double maxHeight,
) {
  double ymin = obj.box_2d[0] / 1000.0 * maxHeight;
  double xmin = obj.box_2d[1] / 1000.0 * maxWidth;
  double ymax = obj.box_2d[2] / 1000.0 * maxHeight;
  double xmax = obj.box_2d[3] / 1000.0 * maxWidth;

  return Positioned(
    top: ymin,
    left: xmin,
    width: xmax - xmin,
    height: ymax - ymin,
    child: Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.cyanAccent, width: 2),
        color: Colors.cyanAccent.withOpacity(0.15),
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          color: Colors.black87,
          child: Text(
            obj.label,
            style: TextStyle(
              color: Colors.cyanAccent,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ),
  );
}
