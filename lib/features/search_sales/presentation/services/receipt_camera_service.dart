import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class ReceiptCameraService {
  const ReceiptCameraService();

  Future<bool> requestAccess() async =>
      (await Permission.camera.request()).isGranted;

  Future<CameraController> createCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) throw StateError('No camera available');

    final device = cameras.firstWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    return CameraController(
      device,
      ResolutionPreset.veryHigh,
      enableAudio: false,
    );
  }
}
