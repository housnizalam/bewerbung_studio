import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

import 'package:bewerbung_studio/features/projects/models/project_image_format.dart';
import 'package:bewerbung_studio/features/projects/services/project_image_processor.dart';

// ==================================================
// SECTION: Project Image Processor Tests
// ==================================================

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const processor = ProjectImageProcessor();

  // ==================================================
  // SECTION: Test Image Creation
  // ==================================================

  Future<Uint8List> createImage({
    required int width,
    required int height,
    bool colorBands = false,
  }) async {
    final recorder = ui.PictureRecorder();

    final canvas = ui.Canvas(recorder);

    if (colorBands) {
      // Left quarter: red.
      canvas.drawRect(
        ui.Rect.fromLTWH(0, 0, width / 4, height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFFFF0000),
      );

      // Center half: green.
      canvas.drawRect(
        ui.Rect.fromLTWH(width / 4, 0, width / 2, height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFF00FF00),
      );

      // Right quarter: blue.
      canvas.drawRect(
        ui.Rect.fromLTWH(width * 3 / 4, 0, width / 4, height.toDouble()),
        ui.Paint()..color = const ui.Color(0xFF0000FF),
      );
    } else {
      canvas.drawColor(const ui.Color(0xFF2563EB), ui.BlendMode.src);
    }

    final picture = recorder.endRecording();

    try {
      final image = await picture.toImage(width, height);

      try {
        final data = await image.toByteData(format: ui.ImageByteFormat.png);

        return data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      } finally {
        image.dispose();
      }
    } finally {
      picture.dispose();
    }
  }

  // ==================================================
  // SECTION: Read Image Dimensions
  // ==================================================

  Future<({int width, int height})> readDimensions(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);

    try {
      final frame = await codec.getNextFrame();

      final image = frame.image;

      try {
        return (width: image.width, height: image.height);
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  }

  // ==================================================
  // SECTION: Landscape Format
  // ==================================================

  test('Produces a landscape image with a 16:9 aspect ratio', () async {
    final source = await createImage(width: 1200, height: 900);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.landscape,
    );

    final dimensions = await readDimensions(result);

    expect(dimensions.width, 1200);
    expect(dimensions.height, 675);

    expect(dimensions.width / dimensions.height, closeTo(16 / 9, 0.0001));
  });

  // ==================================================
  // SECTION: Portrait Format
  // ==================================================

  test('Produces a portrait image with a 3:4 aspect ratio', () async {
    final source = await createImage(width: 1200, height: 800);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.portrait,
    );

    final dimensions = await readDimensions(result);

    expect(dimensions.width, 600);
    expect(dimensions.height, 800);

    expect(dimensions.width / dimensions.height, closeTo(3 / 4, 0.0001));
  });

  // ==================================================
  // SECTION: Square Format
  // ==================================================

  test('Produces a square image with a 1:1 aspect ratio', () async {
    final source = await createImage(width: 1200, height: 800);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.square,
    );

    final dimensions = await readDimensions(result);

    expect(dimensions.width, 800);
    expect(dimensions.height, 800);
  });

  // ==================================================
  // SECTION: Maximum Image Dimension
  // ==================================================

  test('Resizes large images to the maximum allowed dimension', () async {
    final source = await createImage(width: 2000, height: 1500);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.landscape,
    );

    final dimensions = await readDimensions(result);

    expect(dimensions.width, 1600);
    expect(dimensions.height, 900);
  });

  // ==================================================
  // SECTION: No Artificial Upscaling
  // ==================================================

  test('Does not upscale small images', () async {
    final source = await createImage(width: 320, height: 180);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.landscape,
    );

    final dimensions = await readDimensions(result);

    expect(dimensions.width, 320);
    expect(dimensions.height, 180);
  });

  // ==================================================
  // SECTION: Center Crop Verification
  // ==================================================

  test('Preserves the center of the image when cropping', () async {
    final source = await createImage(width: 400, height: 200, colorBands: true);

    final result = await processor.process(
      bytes: source,
      format: ProjectImageFormat.square,
    );

    final codec = await ui.instantiateImageCodec(result);

    try {
      final frame = await codec.getNextFrame();

      final image = frame.image;

      try {
        expect(image.width, 200);
        expect(image.height, 200);

        final pixels = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );

        expect(pixels, isNotNull);

        // Verify pixels near both edges and in the center.
        for (final x in [10, 100, 190]) {
          const y = 100;

          final offset = (y * image.width + x) * 4;

          expect(pixels!.getUint8(offset), 0);
          expect(pixels.getUint8(offset + 1), 255);
          expect(pixels.getUint8(offset + 2), 0);
          expect(pixels.getUint8(offset + 3), 255);
        }
      } finally {
        image.dispose();
      }
    } finally {
      codec.dispose();
    }
  });

  // ==================================================
  // SECTION: Empty Image Validation
  // ==================================================

  test('Rejects an empty image', () async {
    await expectLater(
      processor.process(
        bytes: Uint8List(0),
        format: ProjectImageFormat.landscape,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Invalid Image Data
  // ==================================================

  test('Rejects invalid image data', () async {
    await expectLater(
      processor.process(
        bytes: Uint8List.fromList([1, 2, 3, 4]),
        format: ProjectImageFormat.landscape,
      ),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Maximum Input File Size
  // ==================================================

  test('Rejects input larger than the allowed file size', () async {
    final bytes = Uint8List(ProjectImageProcessor.maxInputBytes + 1);

    await expectLater(
      processor.process(bytes: bytes, format: ProjectImageFormat.landscape),
      throwsA(isA<FormatException>()),
    );
  });

  // ==================================================
  // SECTION: Minimum Image Size
  // ==================================================

  test('Rejects images too small for the selected format', () async {
    final source = await createImage(width: 8, height: 8);

    await expectLater(
      processor.process(bytes: source, format: ProjectImageFormat.landscape),
      throwsA(isA<FormatException>()),
    );
  });
}
