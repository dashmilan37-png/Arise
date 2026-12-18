import 'dart:io';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

const _orientations = <DeviceOrientation, int>{
  DeviceOrientation.portraitUp: 0,
  DeviceOrientation.landscapeLeft: 90,
  DeviceOrientation.portraitDown: 180,
  DeviceOrientation.landscapeRight: 270,
};

/// Accept only documented single-plane stream formats. Never reinterpret an
/// incompatible YUV frame as valid evidence.
InputImage? cameraInput(CameraImage image, CameraController controller) {
  final camera = controller.description;
  var rotation = camera.sensorOrientation;
  if (Platform.isAndroid) {
    final orientation = _orientations[controller.value.deviceOrientation];
    if (orientation == null) return null;
    rotation = camera.lensDirection == CameraLensDirection.front
        ? (rotation + orientation) % 360
        : (rotation - orientation + 360) % 360;
  }
  final inputRotation = InputImageRotationValue.fromRawValue(rotation);
  final format = InputImageFormatValue.fromRawValue(image.format.raw);
  if (inputRotation == null || format == null || image.planes.length != 1) return null;
  if (Platform.isAndroid && format != InputImageFormat.nv21) return null;
  if (Platform.isIOS && format != InputImageFormat.bgra8888) return null;
  final plane = image.planes.single;
  return InputImage.fromBytes(
    bytes: plane.bytes,
    metadata: InputImageMetadata(
      size: Size(image.width.toDouble(), image.height.toDouble()),
      rotation: inputRotation, format: format, bytesPerRow: plane.bytesPerRow,
    ),
  );
}
