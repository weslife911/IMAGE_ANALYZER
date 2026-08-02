part of 'image_bloc.dart';

sealed class ImageState {}

final class ImageInitialState extends ImageState {}

class ImageLoadingState extends ImageState {}

class ImagesLoadedState extends ImageState {
  final List<MediaItem> images;
  ImagesLoadedState({required this.images});
}

class ImageErrorState extends ImageState {
  final String message;
  ImageErrorState({required this.message});
}
