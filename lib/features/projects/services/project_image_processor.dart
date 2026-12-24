import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/project_image_format.dart';

// ==================================================
// SECTION: Project Image Processor
// ==================================================

class ProjectImageProcessor {
  const ProjectImageProcessor();

  // ==================================================
  // SECTION: Image Processing Limits
  // ==================================================

  static const int maxImageDimension = 1600;

  static const int maxInputBytes = 20 * 1024 * 1024;

  static const int maxSourcePixels = 40000000;

  // ==================================================
  // SECTION: Process Project Image
  // ==================================================

  Future<Uint8List> process({
    required Uint8List bytes,
    required ProjectImageFormat format,
  }) async {
    _validateInput(bytes);

    final source = await _decodeImage(bytes);

    try {
      final cropRect = _calculateCropRect(source, format);

      final outputSize = _calculateOutputSize(source, format);

      return await _renderImage(
        source: source,
        cropRect: cropRect,
        outputWidth: outputSize.width,
        outputHeight: outputSize.height,
      );
    } finally {
      source.dispose();
    }
  }

  // ==================================================
  // SECTION: Input Validation
  // ==================================================

  void _validateInput(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException('The image file is empty.');
    }

    if (bytes.length > maxInputBytes) {
      throw const FormatException('The image file is too large.');
    }
  }

  // ==================================================
  // SECTION: Decode Source Image
  // ==================================================

  Future<ui.Image> _decodeImage(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);

    try {
      final descriptor = await ui.ImageDescriptor.encoded(buffer);

      try {
        if (descriptor.width * descriptor.height > maxSourcePixels) {
          throw const FormatException('Image dimensions are too large.');
        }

        final codec = await descriptor.instantiateCodec();

        try {
          final frame = await codec.getNextFrame();

          return frame.image;
        } finally {
          codec.dispose();
        }
      } finally {
        descriptor.dispose();
      }
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Invalid or unsupported image data.');
    } finally {
      buffer.dispose();
    }
  }

  // ==================================================
  // SECTION: Calculate Center Crop
  // ==================================================

  ui.Rect _calculateCropRect(ui.Image source, ProjectImageFormat format) {
    final sourceWidth = source.width.toDouble();
    final sourceHeight = source.height.toDouble();

    final targetRatio = format.aspectRatio;

    final cropWidth = math.min(sourceWidth, sourceHeight * targetRatio);

    final cropHeight = cropWidth / targetRatio;

    final left = (sourceWidth - cropWidth) / 2;

    final top = (sourceHeight - cropHeight) / 2;

    return ui.Rect.fromLTWH(left, top, cropWidth, cropHeight);
  }

  // ==================================================
  // SECTION: Calculate Output Size
  // ==================================================

  ({int width, int height}) _calculateOutputSize(
    ui.Image source,
    ProjectImageFormat format,
  ) {
    final widthUnits = format.widthUnits;
    final heightUnits = format.heightUnits;

    final maxSourceScale = math.min(
      source.width ~/ widthUnits,
      source.height ~/ heightUnits,
    );

    final largestUnit = math.max(widthUnits, heightUnits);

    final maxAllowedScale = maxImageDimension ~/ largestUnit;

    final scale = math.min(maxSourceScale, maxAllowedScale);

    if (scale < 1) {
      throw const FormatException(
        'The image is too small for the selected format.',
      );
    }

    return (width: widthUnits * scale, height: heightUnits * scale);
  }

  // ==================================================
  // SECTION: Render Processed Image
  // ==================================================

  Future<Uint8List> _renderImage({
    required ui.Image source,
    required ui.Rect cropRect,
    required int outputWidth,
    required int outputHeight,
  }) async {
    final recorder = ui.PictureRecorder();

    final canvas = ui.Canvas(recorder);

    final destination = ui.Rect.fromLTWH(
      0,
      0,
      outputWidth.toDouble(),
      outputHeight.toDouble(),
    );

    canvas.drawImageRect(
      source,
      cropRect,
      destination,

      ui.Paint()..filterQuality = ui.FilterQuality.high,
    );

    final picture = recorder.endRecording();

    try {
      final processedImage = await picture.toImage(outputWidth, outputHeight);

      try {
        final data = await processedImage.toByteData(
          format: ui.ImageByteFormat.png,
        );

        if (data == null) {
          throw StateError('Image encoding failed.');
        }

        return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        processedImage.dispose();
      }
    } finally {
      picture.dispose();
    }
  }
}
