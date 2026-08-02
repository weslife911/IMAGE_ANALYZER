import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_analyze/model/image_model.dart';
import 'package:image_analyze/repository/image_repository.dart';

part 'image_event.dart';
part 'image_state.dart';

class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final ImageRepository imageRepository;

  ImageBloc({required this.imageRepository}) : super(ImageInitialState()) {
    on<LoadImagesEvent>((event, emit) async {
      emit(ImageLoadingState());
      try {
        final images = await imageRepository.fetchImages();
        emit(ImagesLoadedState(images: images));
      } catch (e) {
        emit(ImageErrorState(message: e.toString()));
      }
    });
  }
}
