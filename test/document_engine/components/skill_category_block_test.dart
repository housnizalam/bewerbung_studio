import 'package:bewerbung_studio/document_engine/components/document_pagination.dart';
import 'package:bewerbung_studio/document_engine/components/resume_flow.dart';
import 'package:bewerbung_studio/document_engine/components/skill_category_block.dart';
import 'package:bewerbung_studio/document_engine/theme/document_style.dart';
import 'package:bewerbung_studio/features/skills/models/skill.dart';
import 'package:bewerbung_studio/features/skills/models/skill_category.dart';
import 'package:bewerbung_studio/features/skills/models/skill_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

SkillCategoryBlock _block() => SkillCategoryBlock(
  continuedLabel: 'Fortsetzung',
  header: (title, {required first, required continued}) => pw.Text(title),
);

int _columns(ResumePart part) =>
    (part.child as pw.Row).children.whereType<pw.Expanded>().length;

void main() {
  test('category names wrap at spaces and existing hyphens', () {
    expect(SkillCategoryBlock.tokens('Cross-Platform-Entwicklung'), [
      'Cross-',
      'Platform-',
      'Entwicklung',
    ]);
    expect(SkillCategoryBlock.tokens('DevOps, Cloud & Infrastruktur'), [
      'DevOps, ',
      'Cloud ',
      '& ',
      'Infrastruktur',
    ]);
    expect(SkillCategoryBlock.tokens('Backend · Fortsetzung'), [
      'Backend ',
      '· Fortsetzung',
    ]);
    expect(SkillCategoryBlock.tokens('Datenbanken'), ['Datenbanken']);
  });

  test('categorized skills keep two columns in saved order', () {
    final groups = [
      SkillGroup(
        category: const SkillCategory(id: 'a', name: 'Acht'),
        skills: [
          for (var index = 1; index <= 8; index++)
            Skill(id: 'a$index', name: 'Kurz$index'),
        ],
      ),
      SkillGroup(
        category: const SkillCategory(id: 'b', name: 'Drei'),
        skills: [
          for (var index = 1; index <= 3; index++)
            Skill(id: 'b$index', name: 'Lang$index'),
        ],
      ),
    ];
    final entries = DocumentPagination.skillGroups(
      groups,
      DocumentStyle.body,
      block: _block(),
    ).toList();

    expect(entries, hasLength(6));
    expect(entries[0].first.block?.id, 'a');
    expect(entries[0].first.block?.continuation, isNotNull);
    expect(_columns(entries[0].last), 2);
    for (final entry in entries.sublist(1, 4)) {
      expect(entry.where((part) => part.block != null), hasLength(1));
      expect(_columns(entry.single), 2);
    }
    expect(entries[4].first.block?.id, 'b');
    expect(_columns(entries[4].last), 2);
    expect(_columns(entries[5].single), 2);
    expect(DocumentPagination.packRows(['1', '2', '3'], columns: 2), [
      ['1', '2'],
      ['3'],
    ]);
  });

  test('uncategorized skills keep their flat adaptive layout', () {
    final rows = DocumentPagination.skills([
      for (var index = 1; index <= 6; index++) 'Kurz$index',
    ], DocumentStyle.body).toList();
    expect(rows, hasLength(2));
    expect(_columns(rows.first.single), 3);
  });

  test('a sidebar category lists one skill per entry under its heading', () {
    final entries = DocumentPagination.skillGroups(
      [
        SkillGroup(
          category: const SkillCategory(id: 'a', name: 'Backend'),
          skills: const [
            Skill(id: '1', name: 'C#'),
            Skill(id: '2', name: 'SQL'),
          ],
        ),
        SkillGroup(
          category: null,
          skills: const [Skill(id: '3', name: 'Teamführung')],
        ),
      ],
      DocumentStyle.body,
      block: _block(),
      sidebar: true,
      bullets: true,
    ).toList();

    expect(entries, hasLength(3));
    expect(entries[0], hasLength(2));
    expect(entries[0].first.block?.id, 'a');
    expect(entries[1].where((part) => part.block != null), hasLength(1));
    expect(entries[2].first.block, isNull);
  });
}
