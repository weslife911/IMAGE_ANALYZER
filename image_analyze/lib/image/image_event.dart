part of 'image_bloc.dart';

sealed class ImageEvent {}

class LoadImagesEvent extends ImageEvent {}

class AnalyzeSingleAssetEvent extends ImageEvent {
  final int assetId;
  AnalyzeSingleAssetEvent({required this.assetId});
}
