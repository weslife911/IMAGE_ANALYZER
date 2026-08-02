import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_analyze/image/image_bloc.dart';
import 'package:image_analyze/repository/image_repository.dart';
import 'package:image_analyze/screens/images_gallery_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (context) => ImageRepository(),
      child: BlocProvider(
        create: (context) => ImageBloc(
          imageRepository: RepositoryProvider.of<ImageRepository>(context),
        )..add(LoadImagesEvent()),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Image Analyze',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),
          home: ImagesGalleryScreen(),
        ),
      ),
    );
  }
}
