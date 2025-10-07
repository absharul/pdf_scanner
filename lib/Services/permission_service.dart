import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request camera and storage permissions
  Future<bool> requestScanPermissions() async {
    // For Android 13 (API 33) and above, we don't need WRITE_EXTERNAL_STORAGE
    // because we're using app-specific storage (getApplicationDocumentsDirectory)
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      
      if (androidInfo >= 33) {
        // Android 13+: Only need camera permission
        // Photos and media permissions are different
        final cameraStatus = await Permission.camera.request();
        
        if (!cameraStatus.isGranted) {
          return false;
        }
        
        // For gallery/media access on Android 13+
        final photos = await Permission.photos.request();
        return cameraStatus.isGranted && 
               (photos.isGranted || photos.isLimited);
      } else {
        // Android 12 and below: Need camera and storage
        Map<Permission, PermissionStatus> statuses = await [
          Permission.camera,
          Permission.storage,
        ].request();

        return statuses[Permission.camera]!.isGranted &&
            (statuses[Permission.storage]!.isGranted ||
                statuses[Permission.storage]!.isLimited);
      }
    } else if (Platform.isIOS) {
      // iOS: Camera and photos
      Map<Permission, PermissionStatus> statuses = await [
        Permission.camera,
        Permission.photos,
      ].request();

      return statuses[Permission.camera]!.isGranted &&
          (statuses[Permission.photos]!.isGranted ||
              statuses[Permission.photos]!.isLimited);
    }
    
    // Fallback for other platforms
    final cameraStatus = await Permission.camera.request();
    return cameraStatus.isGranted;
  }

  /// Check if permissions are granted
  Future<bool> hasPermissions() async {
    if (Platform.isAndroid) {
      final androidInfo = await _getAndroidVersion();
      
      if (androidInfo >= 33) {
        final cameraStatus = await Permission.camera.status;
        final photosStatus = await Permission.photos.status;
        
        return cameraStatus.isGranted &&
            (photosStatus.isGranted || photosStatus.isLimited);
      } else {
        final cameraStatus = await Permission.camera.status;
        final storageStatus = await Permission.storage.status;
        
        return cameraStatus.isGranted &&
            (storageStatus.isGranted || storageStatus.isLimited);
      }
    } else if (Platform.isIOS) {
      final cameraStatus = await Permission.camera.status;
      final photosStatus = await Permission.photos.status;
      
      return cameraStatus.isGranted &&
          (photosStatus.isGranted || photosStatus.isLimited);
    }
    
    final cameraStatus = await Permission.camera.status;
    return cameraStatus.isGranted;
  }

  /// Get Android SDK version
  Future<int> _getAndroidVersion() async {
    if (!Platform.isAndroid) return 0;
    
    // This is a simplified version. In production, use device_info_plus package
    // For now, we'll assume Android 13+ to handle permissions correctly
    try {
      // You can use device_info_plus package for accurate version
      return 33; // Default to Android 13+
    } catch (e) {
      return 33;
    }
  }

  /// Open app settings
  Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Show permission rationale
  String getPermissionRationale() {
    if (Platform.isAndroid) {
      return 'Camera permission is required to scan documents. '
             'Photos permission is required to save scanned images.';
    } else if (Platform.isIOS) {
      return 'Camera and Photos permissions are required to scan and save documents.';
    }
    return 'Camera permission is required to scan documents.';
  }
}