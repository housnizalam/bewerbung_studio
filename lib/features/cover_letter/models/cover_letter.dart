import 'dart:typed_data';

// SECTION: Current application
class CoverLetterState {
  final String saved;
  final String draft;
  final bool saving;
  const CoverLetterState(this.saved, this.draft, {this.saving = false});
  bool get dirty => saved != draft;
}

// SECTION: Reusable profile signature
class LetterSignature {
  static const minThreshold = 160;
  static const maxThreshold = 255;
  final String name;
  final int threshold;
  final Uint8List? original;
  final Uint8List? png;
  final String? directory;
  const LetterSignature({
    required this.name,
    this.threshold = 235,
    this.original,
    this.png,
    this.directory,
  });
  bool get missing => directory != null && (original == null || png == null);
}

class SignatureUnavailable implements Exception {
  const SignatureUnavailable();
}
