import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:pdf_scanner/Model/scanned_document.dart';
import 'package:pdf_scanner/Screens/home_screen.dart';
import 'package:pdf_scanner/Utils/app_theme.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  
  // Register adapters
  Hive.registerAdapter(ScannedDocumentAdapter());
  
  // Open boxes
  await Hive.openBox<ScannedDocument>('scanned_documents');

  runApp(const PDFScannerApp());
}

class PDFScannerApp extends StatelessWidget {
  const PDFScannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PDF Scanner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
    );
  }
}