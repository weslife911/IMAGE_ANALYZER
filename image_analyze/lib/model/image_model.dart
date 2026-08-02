import 'dart:convert';

ImageAnalysisResponse imageAnalysisResponseFromJson(String str) =>
    ImageAnalysisResponse.fromJson(json.decode(str));

String imageAnalysisResponseToJson(ImageAnalysisResponse data) =>
    json.encode(data.toJson());

class ImageAnalysisResponse {
  final bool success;
  final String? message;
  final List<MediaItem>? images;
  final Map<String, List<String>>? objectsByAsset;

  ImageAnalysisResponse({
    required this.success,
    this.message,
    this.images,
    this.objectsByAsset,
  });

  factory ImageAnalysisResponse.fromJson(Map<String, dynamic> json) {
    // Safely parse dynamic keys for object analysis mappings if returned at root level
    Map<String, List<String>>? parsedObjects;

    // Check if extra keys exist that represent asset object arrays (e.g., "id_1": [...])
    final dynamicMap = Map<String, dynamic>.from(json);
    final extractedObjects = <String, List<String>>{};

    dynamicMap.forEach((key, value) {
      if (key.startsWith('id_') && value is List) {
        extractedObjects[key] = List<String>.from(
          value.map((x) => x.toString()),
        );
      }
    });

    if (extractedObjects.isNotEmpty) {
      parsedObjects = extractedObjects;
    } else if (json["objectsByAsset"] != null) {
      parsedObjects = Map<String, List<String>>.from(
        json["objectsByAsset"].map((k, v) => MapEntry(k, List<String>.from(v))),
      );
    }

    return ImageAnalysisResponse(
      success: json["success"] ?? true,
      message: json["message"],
      images: json["images"] == null
          ? []
          : List<MediaItem>.from(
              json["images"].map((x) => MediaItem.fromJson(x)),
            ),
      objectsByAsset: parsedObjects,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      "success": success,
      "message": message,
      "images": images?.map((x) => x.toJson()).toList(),
    };

    if (objectsByAsset != null) {
      data.addAll(objectsByAsset!);
    }

    return data;
  }
}

class MediaItem {
  final int id;
  final String imageUrl;

  MediaItem({required this.id, required this.imageUrl});

  factory MediaItem.fromJson(Map<String, dynamic> json) =>
      MediaItem(id: json["id"], imageUrl: json["imageUrl"]);

  Map<String, dynamic> toJson() => {"id": id, "imageUrl": imageUrl};
}

class DetectedObject {
  final String label;
  final List<int> box_2d;

  DetectedObject({required this.label, required this.box_2d});

  factory DetectedObject.fromJson(Map<String, dynamic> json) {
    return DetectedObject(
      label: json['label'] ?? 'object',
      box_2d: List<int>.from(json['box_2d'] ?? [0, 0, 0, 0]),
    );
  }
}
