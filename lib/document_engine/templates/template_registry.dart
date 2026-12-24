import 'classic_template.dart';
import 'document_template.dart';

abstract final class TemplateRegistry {
  static const List<DocumentTemplate> available = [ClassicTemplate()];
  static DocumentTemplate resolve(String id) =>
      available.firstWhere((template) => template.id == id);
}
