import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_analyze/model/image_model.dart';

class ImageRepository {
  final String baseUrl = 'https://image-analyzer-ruby.vercel.app';

  Future<List<MediaItem>> fetchImages() async {
    final response = await http.get(Uri.parse('$baseUrl/images'));
    if (response.statusCode == 200) {
      final data = imageAnalysisResponseFromJson(response.body);
      return data.images ?? [];
    }
    throw Exception('Failed to load images');
  }

  Future<List<DetectedObject>> analyzeSingleAssetWithBoxes(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/images/$id/analyze'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List objectsList = data['objects'] ?? [];
      return objectsList.map((item) => DetectedObject.fromJson(item)).toList();
    }
    throw Exception('Failed to analyze asset boxes');
  }
}
