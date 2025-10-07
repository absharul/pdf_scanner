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
      final pdf = pw.Document();

      for (var imageFile in images) {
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
      
      // Create a 'PDFs' subfolder if it doesn't exist
      final pdfDir = Directory('${directory.path}/PDFs');
      if (!await pdfDir.exists()) {
        await pdfDir.create(recursive: true);
      }

      // Save the PDF
      final file = File('${pdfDir.path}/$fileName.pdf');
      await file.writeAsBytes(await pdf.save());

      return file;
    } catch (e) {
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
      }
    } catch (e) {
      throw Exception('Failed to delete PDF: $e');
    }
  }
}