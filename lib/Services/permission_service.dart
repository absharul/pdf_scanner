import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Request camera and storage permissions
  Future<bool> requestScanPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.storage,
    ].request();

    return statuses[Permission.camera]!.isGranted &&
        (statuses[Permission.storage]!.isGranted ||
            statuses[Permission.storage]!.isLimited);
  }

  /// Check if permissions are granted
  Future<bool> hasPermissions() async {
    final cameraStatus = await Permission.camera.status;
    final storageStatus = await Permission.storage.status;

    return cameraStatus.isGranted &&
        (storageStatus.isGranted || storageStatus.isLimited);
  }

  /// Open app settings
  Future<void> openSettings() async {
    await openAppSettings();
  }
}