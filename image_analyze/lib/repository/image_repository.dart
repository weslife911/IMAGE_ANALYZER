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

  Future<ImageAnalysisResponse> fetchAnalysis() async {
    final response = await http.get(Uri.parse('$baseUrl/images/analyze'));
    if (response.statusCode == 200) {
      return imageAnalysisResponseFromJson(response.body);
    }
    throw Exception('Failed to load analysis');
  }
}
