import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

// SECTION: Estimate local paper brightness without changing ink RGB
abstract final class SignatureProcessor {
  static Uint8List process(Uint8List original, int threshold) {
    final decoder = img.findDecoderForData(original);
    if (decoder is! img.PngDecoder && decoder is! img.JpegDecoder) {
      throw const FormatException('Unsupported signature');
    }
    final info = decoder!.startDecode(original);
    if (info == null || info.width * info.height > 40000000) {
      throw const FormatException('Invalid signature dimensions');
    }
    final decoded = decoder.decodeFrame(0);
    if (decoded == null) {
      throw const FormatException('Cannot decode signature');
    }
    final image = img
        .bakeOrientation(decoded)
        .convert(format: img.Format.uint8, numChannels: 4);
    final width = image.width, height = image.height;
    final paper = Uint8List(width * height);
    for (final pixel in image) {
      paper[pixel.y * width + pixel.x] = pixel.a == 0 ? 255 : _darkest(pixel);
    }
    // A grayscale morphological closing fills narrow ink valleys while
    // retaining broad changes in illumination, including cast shadows.
    final radius = (math.min(width, height) / 35).round().clamp(3, 60);
    final scratch = Uint8List(paper.length);
    for (final maximum in [true, false]) {
      _filter(paper, scratch, width, height, radius, maximum);
      _filter(scratch, paper, height, width, radius, maximum);
    }
    final noise = (255 - threshold) * 0.65;
    int left = width, top = height, right = -1, bottom = -1;
    for (final pixel in image) {
      if (pixel.a == 0) continue;
      final level = _darkest(pixel);
      final background = paper[pixel.y * width + pixel.x];
      // At the highest slider setting only pure white is removed completely.
      final reference = threshold == 255 ? 255 : background;
      final contrast = 255 * (reference - level) / math.max(1, reference);
      final chroma = math.max(pixel.r, math.max(pixel.g, pixel.b)) - level;
      // Dense ink can be wider than the closing kernel. Preserve its core.
      final signal = math.max(math.max(contrast, chroma - 8), 90.0 - level);
      // A soft transition avoids hard stair-steps along antialiased strokes.
      final opacity = ((signal - noise) / 24).clamp(0.0, 1.0);
      if (opacity < 1) {
        pixel.a = (pixel.a * opacity * opacity * (3 - 2 * opacity)).round();
      }
      if (pixel.a == 0) continue;
      if (pixel.x < left) left = pixel.x;
      if (pixel.x > right) right = pixel.x;
      if (pixel.y < top) top = pixel.y;
      if (pixel.y > bottom) bottom = pixel.y;
    }
    if (right < left) throw const FormatException('No signature strokes');
    final crop = img.copyCrop(
      image,
      x: left,
      y: top,
      width: right - left + 1,
      height: bottom - top + 1,
    );
    return img.encodePng(crop);
  }

  static int _darkest(img.Pixel pixel) =>
      math.min(pixel.r, math.min(pixel.g, pixel.b)).toInt();

  // SECTION: Separable max/min filter, transposing output for the next pass.
  // A monotonic queue keeps the cost linear even on large scans.
  static void _filter(
    Uint8List input,
    Uint8List output,
    int width,
    int height,
    int radius,
    bool maximum,
  ) {
    final queue = Int32List(width);
    for (var y = 0; y < height; y++) {
      final row = y * width;
      var head = 0, tail = 0, next = 0;
      for (var x = 0; x < width; x++) {
        while (head < tail && queue[head] < x - radius) {
          head++;
        }
        while (next < width && next <= x + radius) {
          final value = input[row + next];
          while (head < tail) {
            final last = input[row + queue[tail - 1]];
            if (maximum ? last > value : last < value) break;
            tail--;
          }
          queue[tail++] = next++;
        }
        output[x * height + y] = input[row + queue[head]];
      }
    }
  }
}
