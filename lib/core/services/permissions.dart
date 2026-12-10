import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionResult { granted, denied, permanentlyDenied }

/// Meminta izin kamera / mikrofon. Di web, izin diminta langsung oleh browser
/// saat kamera dibuka, jadi dianggap diberikan di sini.
Future<PermissionResult> requestPermission(Permission permission) async {
  if (kIsWeb) return PermissionResult.granted;
  var status = await permission.status;
  if (status.isGranted || status.isLimited) return PermissionResult.granted;
  status = await permission.request();
  if (status.isGranted || status.isLimited) return PermissionResult.granted;
  if (status.isPermanentlyDenied || status.isRestricted) {
    return PermissionResult.permanentlyDenied;
  }
  return PermissionResult.denied;
}

Future<PermissionResult> checkPermission(Permission permission) async {
  if (kIsWeb) return PermissionResult.granted;
  final status = await permission.status;
  if (status.isGranted || status.isLimited) return PermissionResult.granted;
  if (status.isPermanentlyDenied || status.isRestricted) {
    return PermissionResult.permanentlyDenied;
  }
  return PermissionResult.denied;
}

Future<void> openDeviceSettings() => openAppSettings();
