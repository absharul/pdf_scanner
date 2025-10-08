import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PDFService {
  /// Generates a PDF from a list of image files
  Future<File> generatePDF({
    required List<File> images,
    required String fileName,
  }) async {
    try {
      print('Starting PDF generation for: $fileName');
      print('Number of images: ${images.length}');
      
      final pdf = pw.Document();

      for (var i = 0; i < images.length; i++) {
        final imageFile = images[i];
        print('Processing image ${i + 1}: ${imageFile.path}');
        
        final imageBytes = await imageFile.readAsBytes();
        final image = pw.MemoryImage(imageBytes);

        pdf.addPage(
          pw.Page(
            pageFormat: PdfPageFormat.a4,
            margin: const pw.EdgeInsets.all(0),
            build: (pw.Context context) {
              return pw.Center(
                child: pw.Image(
                  image,
                  fit: pw.BoxFit.contain,
                ),
              );
            },
          ),
        );
      }

      // Get the app's documents directory
      final directory = await getApplicationDocumentsDirectory();
      print('App documents directory: ${directory.path}');
      
      // Create a 'PDFs' subfolder if it doesn't exist
      final pdfDir = Directory('${directory.path}/PDFs');
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
        print('Created PDFs directory: ${pdfDir.path}');
      }

      // Save the PDF
      final filePath = '${pdfDir.path}/$fileName.pdf';
      final file = File(filePath);
      
      final pdfBytes = await pdf.save();
      await file.writeAsBytes(pdfBytes);
      
      print('PDF saved successfully at: ${file.path}');
      print('PDF file size: ${await file.length()} bytes');
      print('PDF exists: ${await file.exists()}');

      return file;
    } catch (e, stackTrace) {
      print('PDF generation error: $e');
      print('Stack trace: $stackTrace');
      throw Exception('Failed to generate PDF: $e');
    }
  }

  /// Gets the PDF directory path
  Future<String> getPDFDirectoryPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/PDFs';
  }

  /// Deletes a PDF file
  Future<void> deletePDF(String pdfPath) async {
    try {
      final file = File(pdfPath);
      if (await file.exists()) {
        await file.delete();
        print('Deleted PDF: $pdfPath');
      }
    } catch (e) {
      print('Error deleting PDF: $e');
      throw Exception('Failed to delete PDF: $e');
    }
  }

  /// Check if PDF exists
  Future<bool> pdfExists(String pdfPath) async {
    try {
      final file = File(pdfPath);
      return await file.exists();
    } catch (e) {
      return false;
    }
  }
}