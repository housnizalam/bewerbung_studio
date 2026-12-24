// ==================================================
// SECTION: Project Image Format
// ==================================================

enum ProjectImageFormat {
  landscape(16, 9),
  portrait(3, 4),
  square(1, 1);

  final int widthUnits;
  final int heightUnits;

  const ProjectImageFormat(this.widthUnits, this.heightUnits);

  // ==================================================
  // SECTION: Aspect Ratio
  // ==================================================

  double get aspectRatio => widthUnits / heightUnits;
}
