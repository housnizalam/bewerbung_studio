import 'package:pdf/widgets.dart' as pw;

import '../../core/validation/app_validators.dart';

abstract final class DocumentLinks {
  static pw.AnnotationUrl? annotation(String value) {
    final text = value.trim();
    if (text.isEmpty || RegExp(r'\s').hasMatch(text)) return null;
    if (!text.contains('://') &&
        !text.contains('/') &&
        AppValidators.isValidEmail(text)) {
      return pw.AnnotationUrl(Uri(scheme: 'mailto', path: text).toString());
    }
    if (!text.contains('.') || !AppValidators.isValidUrl(text)) return null;
    final target = text.contains('://') ? text : 'https://$text';
    return pw.AnnotationUrl(Uri.parse(target).toString());
  }

  static pw.AnnotationUrl? email(String value) {
    final address = value.trim();
    return address.isNotEmpty && AppValidators.isValidEmail(address)
        ? pw.AnnotationUrl(Uri(scheme: 'mailto', path: address).toString())
        : null;
  }

  static pw.AnnotationUrl? web(String value) {
    final text = value.trim();
    if (text.isEmpty || !AppValidators.isValidUrl(text)) return null;
    final uri = Uri.parse(text.contains('://') ? text : 'https://$text');
    return uri.userInfo.isEmpty ? pw.AnnotationUrl(uri.toString()) : null;
  }

  static bool canBreak(String value, {bool linked = false}) =>
      value.length > (linked ? 16 : 21) && !RegExp(r'\s').hasMatch(value);

  static List<String> breakToken(String token) {
    final parts = <String>[];
    var remaining = token;
    final separator = RegExp(r'[/@?&=#._+-](?![/@?&=#._+-])');
    while (remaining.length > 18) {
      final limit = remaining.length < 28 ? remaining.length ~/ 2 + 3 : 20;
      var end = remaining.lastIndexOf(separator, limit - 1) + 1;
      if (end < 8) end = limit;
      if ((remaining.codeUnitAt(end) & 0xfc00) == 0xdc00) end--;
      parts.add(remaining.substring(0, end));
      remaining = remaining.substring(end);
    }
    parts.add(remaining);
    return parts;
  }

  static pw.Widget text(
    String value,
    pw.TextStyle style, {
    pw.AnnotationUrl? link,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    return pw.RichText(
      text: pw.TextSpan(text: value, style: style, annotation: link),
      textAlign: align,
    );
  }
}
