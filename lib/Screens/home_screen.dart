import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:pdf_scanner/Model/scanned_document.dart';
import 'package:pdf_scanner/Screens/Editor/filter_screen.dart';
import 'package:pdf_scanner/Services/image_service.dart';
import 'package:pdf_scanner/Services/pdf_service.dart';
import 'package:pdf_scanner/Services/permission_service.dart';
import 'package:pdf_scanner/Services/scanner_service.dart';
import 'package:pdf_scanner/Widgets/generic_widgets.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Box<ScannedDocument> _documentsBox;
  final _permissionService = PermissionService();
  final _scannerService = ScannerService();
  final _pdfService = PDFService();
  final _imageService = ImageService();

  @override
  void initState() {
    super.initState();
    _documentsBox = Hive.box<ScannedDocument>('scanned_documents');
  }

  Future<void> _scanDocument() async {
    try {
      // Check if permissions are already granted
      final hasPerms = await _permissionService.hasPermissions();
      
      if (!hasPerms) {
        // Request permissions
        final granted = await _permissionService.requestScanPermissions();
        
        if (!granted) {
          await Future.delayed(const Duration(milliseconds: 300));
          if (!mounted) return;
          
          // Show dialog with option to open settings
          final openSettings = await ConfirmationDialog.show(
            context: context,
            title: 'Permissions Required',
            message: _permissionService.getPermissionRationale() +
                     '\n\nWould you like to open settings to grant permissions?',
            confirmText: 'Open Settings',
            cancelText: 'Cancel',
          );
          
          if (openSettings == true) {
            await _permissionService.openSettings();
          }
          return;
        }
      }

      // Show loading while scanner initializes
      if (!mounted) return;
      LoadingDialog.show(context, 'Opening scanner...');

      // Scan documents
      final scannedImages = await _scannerService.scanDocuments();
      
      // Hide loading
      if (!mounted) return;
      LoadingDialog.hide(context);

      if (scannedImages == null || scannedImages.isEmpty) {
        return; // User cancelled
      }

      // Navigate to filter screen
      if (!mounted) return;
      _navigateToFilterScreen(scannedImages);
    } catch (e) {
      if (!mounted) return;
      LoadingDialog.hide(context);
      ErrorDialog.show(
        context,
        'Failed to scan document. Please try again.\n\nError: ${e.toString()}',
      );
    }
  }

  Future<void> _navigateToFilterScreen(List<File> images) async {
    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      MaterialPageRoute(
        builder: (context) => FilterScreen(
          images: images,
          onSave: _savePDF,
        ),
      ),
    );
  }

  Future<void> _savePDF({
    required List<File> images,
    required ImageFilterType filterType,
  }) async {
    try {
      // Show file name dialog
      final fileName = await TextInputDialog.show(
        context: context,
        title: 'Save PDF As',
        hintText: 'Enter file name',
        initialValue: 'Scan_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}',
      );

      if (fileName == null || fileName.trim().isEmpty) return;

      // Show loading
      if (!mounted) return;
      LoadingDialog.show(context, 'Processing ${images.length} page(s)...');

      // Apply filters
      final filteredImages = await _imageService.applyFilterToImages(
        images,
        filterType,
      );

      // Generate PDF
      final pdfFile = await _pdfService.generatePDF(
        images: filteredImages,
        fileName: fileName,
      );

      // Create thumbnail
      final thumbnail = await _imageService.createThumbnail(filteredImages.first);

      // Save to database
      final document = ScannedDocument(
        pdfPath: pdfFile.path,
        fileName: fileName,
        creationDate: DateTime.now(),
        thumbnailPath: thumbnail.path,
        pageCount: images.length,
      );
      await _documentsBox.add(document);

      // Hide loading and go back
      if (!mounted) return;
      LoadingDialog.hide(context);
      Navigator.of(context).pop(); // Close filter screen

      // Show success message
      AppSnackBar.show(
        context,
        'PDF saved successfully with ${images.length} page(s)!',
      );
    } catch (e) {
      if (!mounted) return;
      LoadingDialog.hide(context);
      ErrorDialog.show(context, 'Failed to create PDF: $e');
    }
  }

  Future<void> _deleteDocument(ScannedDocument document) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Document',
      message: 'Are you sure you want to delete "${document.fileName}"? This action cannot be undone.',
      confirmText: 'Delete',
      cancelText: 'Cancel',
    );

    if (confirmed != true) return;

    try {
      // Delete files
      await _pdfService.deletePDF(document.pdfPath);
      await _imageService.deleteImage(document.thumbnailPath);

      // Delete from database
      await document.delete();

      if (!mounted) return;
      AppSnackBar.show(context, '${document.fileName} deleted');
    } catch (e) {
      if (!mounted) return;
      ErrorDialog.show(context, 'Failed to delete document: $e');
    }
  }

  void _shareDocument(ScannedDocument document) {
    Share.shareXFiles(
      [XFile(document.pdfPath)],
      text: document.fileName,
    );
  }

  void _openDocument(ScannedDocument document) {
    OpenFile.open(document.pdfPath);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Scanner'),
      ),
      body: ValueListenableBuilder(
        valueListenable: _documentsBox.listenable(),
        builder: (context, Box<ScannedDocument> box, _) {
          final documents = box.values.toList();

          if (documents.isEmpty) {
            return EmptyStateWidget(
              icon: Icons.document_scanner,
              title: 'No Scanned Documents',
              subtitle: 'Tap the button below to scan your first document',
            );
          }

          // Sort by date (newest first)
          documents.sort((a, b) => b.creationDate.compareTo(a.creationDate));

          return ListView.builder(
            padding: const EdgeInsets.all(16).copyWith(bottom: 100),
            itemCount: documents.length,
            itemBuilder: (context, index) {
              return DocumentCard(
                document: documents[index],
                onTap: () => _openDocument(documents[index]),
                onShare: () => _shareDocument(documents[index]),
                onDelete: () => _deleteDocument(documents[index]),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _scanDocument,
        icon: const Icon(Icons.camera_alt),
        label: const Text('Scan Document'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}

/// Document card widget
class DocumentCard extends StatelessWidget {
  final ScannedDocument document;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const DocumentCard({
    super.key,
    required this.document,
    required this.onTap,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  File(document.thumbnailPath),
                  width: 70,
                  height: 90,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 70,
                      height: 90,
                      color: Colors.grey[200],
                      child: const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 16),
              // Document info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      document.fileName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${document.pageCount} ${document.pageCount == 1 ? 'page' : 'pages'}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM d, yyyy • hh:mm a').format(document.creationDate),
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              // Actions menu
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'share') {
                    onShare();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share, size: 20),
                        SizedBox(width: 12),
                        Text('Share'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, size: 20, color: Colors.red),
                        SizedBox(width: 12),
                        Text('Delete', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}