// SECTION: Registered designs and their palette defaults
import '../../features/design/models/document_design.dart';
import '../theme/document_style.dart';

import 'batch_two_template.dart';
import 'classic_template.dart';
import 'document_template.dart';
import 'final_batch_template.dart';
import 'styled_template.dart';

abstract final class TemplateRegistry {
  // Text defaults represent the automatic palette swatch. On colored
  // surfaces, templates still choose their own automatic foreground.
  static Map<DocumentColorRole, int> palette(String id) {
    final primary = resolve(id).defaultColor;
    return {
      DocumentColorRole.primary: primary,
      if (id == 'executive')
        DocumentColorRole.secondary: DocumentStyle.champagneDefault,
      if (id == 'creative')
        DocumentColorRole.secondary: DocumentStyle.coralDefault,
      if (id == 'technical')
        DocumentColorRole.secondary: DocumentStyle.graphiteDefault,
      if (id == 'bold')
        DocumentColorRole.secondary: DocumentStyle.charcoalDefault,
      DocumentColorRole.coverText: switch (id) {
        'classic' ||
        'modern' ||
        'executive' ||
        'creative' ||
        'technical' ||
        'corporate' ||
        'bold' => 0xffffffff,
        _ => primary,
      },
      DocumentColorRole.headingText: switch (id) {
        'modern' || 'technical' => 0xff202e39,
        'bold' || 'creative' => 0xffffffff,
        _ => primary,
      },
      DocumentColorRole.bodyText: 0xff202e39,
    };
  }

  static const List<DocumentTemplate> available = [
    ClassicTemplate(),
    ...StyledTemplate.values,
    ...BatchTwoTemplate.values,
    ...FinalBatchTemplate.values,
  ];
  static DocumentTemplate resolve(String id) =>
      available.firstWhere((template) => template.id == id);
}
