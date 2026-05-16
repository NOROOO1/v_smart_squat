import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Convertit des coordonnées normalisées (0..1) de MediaPipe
/// en Offset dans le canvas utilisé par `CameraPreview` rendu
/// en `BoxFit.cover`.
Offset landmarkToOffset(
  double nx,
  double ny,
  Size canvasSize,
  Size previewSize,
  bool isFront,
) {
  // Scale to cover (BoxFit.cover)
  final scale = math.max(
    canvasSize.width / previewSize.width,
    canvasSize.height / previewSize.height,
  );

  final scaledW = previewSize.width * scale;
  final scaledH = previewSize.height * scale;
  final offsetX = (canvasSize.width - scaledW) / 2.0;
  final offsetY = (canvasSize.height - scaledH) / 2.0;

  double x = nx * scaledW + offsetX;
  double y = ny * scaledH + offsetY;

  if (isFront) {
    x = canvasSize.width - x;
  }

  return Offset(x, y);
}
