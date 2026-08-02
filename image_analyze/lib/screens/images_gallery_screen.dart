import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_analyze/image/image_bloc.dart';
import 'package:image_analyze/repository/image_repository.dart';
import 'package:image_analyze/screens/image_detail_screen.dart';

class ImagesGalleryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Database Media Gallery',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<ImageBloc, ImageState>(
        builder: (context, state) {
          print('Current BLoC State: $state'); // Check your debug console!

          if (state is ImageLoadingState || state is ImageInitialState) {
            return Center(child: CircularProgressIndicator());
          } else if (state is ImageErrorState) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Error: ${state.message}',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            );
          } else if (state is ImagesLoadedState) {
            final images = state.images;

            if (images.isEmpty) {
              return Center(child: Text('No media items found in database.'));
            }

            return GridView.builder(
              padding: EdgeInsets.all(12),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: images.length,
              itemBuilder: (context, index) {
                final img = images[index];

                return Card(
                  clipBehavior: Clip.antiAlias,
                  elevation: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Image.network(
                          img.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Center(
                            child: Icon(Icons.broken_image, color: Colors.grey),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(8.0),
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ImageDetailScreen(
                                  mediaItem: img,
                                  imageRepository: ImageRepository(),
                                ),
                              ),
                            );
                          },
                          child: Text('Analyze'),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return Center(child: Text('Unknown State'));
        },
      ),
    );
  }
}
