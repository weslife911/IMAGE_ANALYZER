import 'package:flutter/material.dart';
import 'package:image_analyze/model/image_model.dart';
import 'package:image_analyze/repository/image_repository.dart';
import 'package:image_analyze/widgets/widgets.dart';

class ImageDetailScreen extends StatefulWidget {
  final MediaItem mediaItem;
  final ImageRepository imageRepository;

  const ImageDetailScreen({
    Key? key,
    required this.mediaItem,
    required this.imageRepository,
  }) : super(key: key);

  @override
  _ImageDetailScreenState createState() => _ImageDetailScreenState();
}

class _ImageDetailScreenState extends State<ImageDetailScreen> {
  bool _isLoading = true;
  List<DetectedObject> _detectedObjects = [];
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchPreciseAnalysis();
  }

  Future<void> _fetchPreciseAnalysis() async {
    try {
      // Assuming your repository method can return the raw list of DetectedObjects
      final objects = await widget.imageRepository.analyzeSingleAssetWithBoxes(
        widget.mediaItem.id,
      );
      setState(() {
        _detectedObjects = objects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Asset #${widget.mediaItem.id} Bounding Boxes',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: InteractiveViewer(
                    minScale: 1.0,
                    maxScale: 4.0,
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return Stack(
                          children: [
                            // Base Image
                            Image.network(
                              widget.mediaItem.imageUrl,
                              fit: BoxFit.contain,
                              width: constraints.maxWidth,
                              height: constraints.maxHeight,
                            ),
                            // Render Bounding Boxes Overlay matching 0-1000 scale
                            if (!_isLoading)
                              ..._detectedObjects.map(
                                (obj) => buildBoundingBoxOverlay(
                                  obj,
                                  constraints.maxWidth,
                                  constraints.maxHeight,
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (_isLoading)
                  Container(
                    color: Colors.black54,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 12),
                          Text(
                            'Extracting precise coordinates...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          // Bottom Summary List
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Detected Entities & Coordinates',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  _isLoading
                      ? Center(child: Text('Analyzing...'))
                      : Expanded(
                          child: ListView.builder(
                            itemCount: _detectedObjects.length,
                            itemBuilder: (context, index) {
                              final obj = _detectedObjects[index];
                              return Container(
                                margin: EdgeInsets.only(bottom: 8),
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.blue.withOpacity(0.2),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      obj.label,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Box: [${obj.box_2d.join(', ')}]',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
