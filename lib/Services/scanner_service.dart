import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_doc_scanner/flutter_doc_scanner.dart';

class ScannerService {
  /// Scans documents using the camera
  Future<List<File>?> scanDocuments() async {
    try {
      final dynamic result = await FlutterDocScanner().getScanDocuments();
      
      List<String>? scannedImagePaths;

      // Handle List response
      if (result is List) {
        scannedImagePaths = result.cast<String>();
      }
      // Handle Map response
      else if (result is Map) {
        final listResult = result.values.firstWhere(
          (value) => value is List,
          orElse: () => null,
        );

        if (listResult != null) {
          scannedImagePaths = (listResult as List).cast<String>();
        }
      }

      if (scannedImagePaths != null && scannedImagePaths.isNotEmpty) {
        return scannedImagePaths.map((path) => File(path)).toList();
      }

      return null;
    } on PlatformException catch (e) {
      throw Exception('Scanner error: ${e.message}');
    } catch (e) {
      throw Exception('Unexpected scanner error: $e');
    }
  }
}