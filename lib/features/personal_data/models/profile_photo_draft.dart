import 'dart:typed_data';

// ==================================================
// SECTION: Profile Photo Draft
// ==================================================

class ProfilePhotoDraft {
  final String savedPath;
  final Uint8List? newBytes;
  final String? newFileName;
  final bool isRemoved;

  const ProfilePhotoDraft({
    this.savedPath = '',
    this.newBytes,
    this.newFileName,
    this.isRemoved = false,
  });

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get hasPhoto => !isRemoved && (newBytes != null || savedPath.isNotEmpty);

  bool get hasNewPhoto => !isRemoved && newBytes != null;

  // ==================================================
  // SECTION: Select New Photo
  // ==================================================

  ProfilePhotoDraft select({
    required Uint8List bytes,
    required String fileName,
  }) {
    return ProfilePhotoDraft(
      savedPath: savedPath,
      newBytes: bytes,
      newFileName: fileName,
    );
  }

  // ==================================================
  // SECTION: Remove Photo
  // ==================================================

  ProfilePhotoDraft remove() {
    return ProfilePhotoDraft(savedPath: savedPath, isRemoved: true);
  }
}
