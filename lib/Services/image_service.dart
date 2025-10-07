import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

enum ImageFilterType { none, grayscale, blackAndWhite }

class ImageService {
  /// Applies a filter to an image
  Future<File> applyFilter(File inputImage, ImageFilterType filterType) async {
    if (filterType == ImageFilterType.none) {
      return inputImage;
    }

    try {
      final bytes = await inputImage.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Could not decode image');
      }

      img.Image processedImage;

      switch (filterType) {
        case ImageFilterType.grayscale:
          processedImage = img.grayscale(image);
          break;
        case ImageFilterType.blackAndWhite:
          processedImage = img.grayscale(image);
          processedImage = img.luminanceThreshold(processedImage, threshold: 128);
          break;
        case ImageFilterType.none:
          processedImage = image;
          break;
      }

      // Save the processed image
      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${tempDir.path}/filtered_$timestamp.jpg';
      
      final newFile = File(path);
      await newFile.writeAsBytes(img.encodeJpg(processedImage, quality: 90));

      return newFile;
    } catch (e) {
      throw Exception('Failed to apply filter: $e');
    }
  }

  /// Applies filter to multiple images
  Future<List<File>> applyFilterToImages(
    List<File> images,
    ImageFilterType filterType,
  ) async {
    final List<File> filteredImages = [];

    for (var image in images) {
      final filtered = await applyFilter(image, filterType);
      filteredImages.add(filtered);
    }

    return filteredImages;
  }

  /// Creates a thumbnail from an image
  Future<File> createThumbnail(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        throw Exception('Could not decode image');
      }

      // Resize to thumbnail size (300px width, maintain aspect ratio)
      final thumbnail = img.copyResize(image, width: 300);

      final tempDir = await getTemporaryDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final path = '${tempDir.path}/thumb_$timestamp.jpg';

      final thumbnailFile = File(path);
      await thumbnailFile.writeAsBytes(img.encodeJpg(thumbnail, quality: 85));

      return thumbnailFile;
    } catch (e) {
      throw Exception('Failed to create thumbnail: $e');
    }
  }

  /// Deletes a temporary image file
  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Silently fail for temporary files
    }
  }
}