import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request camera permission (simplified for scanner plugin)
  Future<bool> requestScanPermissions() async {
    try {
      // The scanner plugin handles its own permissions internally
      // We only need to ensure camera permission is granted
      final cameraStatus = await Permission.camera.request();
      
      if (cameraStatus.isGranted) {
        return true;
      } else if (cameraStatus.isPermanentlyDenied) {
        // User has permanently denied, need to open settings
        return false;
      } else {
        // Permission denied but can be requested again
        return false;
      }
    } catch (e) {
      print('Permission error: $e');
      return false;
    }
  }

  /// Check if camera permission is granted
  Future<bool> hasPermissions() async {
    try {
      final cameraStatus = await Permission.camera.status;
      return cameraStatus.isGranted;
    } catch (e) {
      print('Permission check error: $e');
      return false;
    }
  }

  /// Check if permission is permanently denied
  Future<bool> isPermanentlyDenied() async {
    final cameraStatus = await Permission.camera.status;
    return cameraStatus.isPermanentlyDenied;
  }

  /// Open app settings
  Future<void> openSettings() async {
    await openAppSettings();
  }

  /// Get permission rationale message
  String getPermissionRationale() {
    return 'Camera permission is required to scan documents.\n\n'
           'Please grant camera access to continue.';
  }
}