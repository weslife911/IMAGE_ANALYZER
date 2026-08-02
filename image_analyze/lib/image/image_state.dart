part of 'image_bloc.dart';

sealed class ImageState {}

final class ImageInitial extends ImageState {}

class ImageLoadingState extends ImageState {}

class ImageSuccessState extends ImageState {
  final List<MediaItem> images;
  final ImageAnalysisResponse analysis;

  ImageSuccessState({required this.images, required this.analysis});
}

class ImageErrorState extends ImageState {
  final String message;

  ImageErrorState({required this.message});
}
