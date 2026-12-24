import 'package:pdf/widgets.dart' as pw;

import '../models/document_data.dart';
import '../theme/document_style.dart';

// SECTION: Templates own their page composition, not persistence or selection.
abstract interface class DocumentTemplate {
  String get id;
  String get name;
  int get defaultColor;
  pw.Page cover(DocumentData data, pw.ThemeData fonts, DocumentStyle style);
  pw.PageTheme letterTheme(pw.ThemeData fonts, DocumentStyle style);
  pw.MultiPage resume(
    DocumentData data,
    pw.ThemeData fonts,
    DocumentStyle style,
  );
}
