import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_analyze/model/image_model.dart';
import 'package:image_analyze/repository/image_repository.dart';

part 'image_event.dart';
part 'image_state.dart';

class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final ImageRepository imageRepository = ImageRepository();

  ImageBloc() : super(ImageInitial()) {
    on<LoadImagesAndAnalysisEvent>((event, emit) async {
      emit(ImageLoadingState());
      try {
        // Fetch images and analysis data concurrently
        final imagesFuture = imageRepository.fetchImages();
        final analysisFuture = imageRepository.fetchAnalysis();

        final results = await Future.wait([imagesFuture, analysisFuture]);

        emit(
          ImageSuccessState(
            images: results[0] as List<MediaItem>,
            analysis: results[1] as ImageAnalysisResponse,
          ),
        );
      } catch (e) {
        emit(ImageErrorState(message: e.toString()));
      }
    });
  }
}
