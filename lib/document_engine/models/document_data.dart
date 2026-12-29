import 'dart:typed_data';

import '../../features/personal_data/models/personal_data.dart';
import '../../features/work_experience/models/work_experience.dart';
import '../../features/skills/models/skill.dart';
import '../../features/skills/models/skill_category.dart';
import '../../features/skills/models/skill_group.dart';
import '../../features/languages/models/language.dart';
import '../../features/education/models/education_entry.dart';
import '../../features/projects/models/project_entry.dart';
import '../../features/custom_sections/models/custom_section.dart';

// SECTION: Ordered snapshot shared by all layouts
class DocumentData {
  final PersonalData personalData;
  final String coverLetter, signatureName, languageCode;
  final Uint8List? signaturePng, photoBytes;
  final List<Skill> skills;
  final List<SkillCategory> skillCategories;
  final List<Language> languages;
  final List<WorkExperience> experiences;
  final List<EducationEntry> educationEntries;
  final List<ProjectEntry> projects;
  final List<CustomSection> customSections;
  final Map<String, Uint8List> projectImages;
  DocumentData({
    required this.personalData,
    this.coverLetter = '',
    this.signatureName = '',
    this.languageCode = 'de',
    this.signaturePng,
    this.photoBytes,
    List<Skill> skills = const [],
    List<SkillCategory> skillCategories = const [],
    List<Language> languages = const [],
    List<WorkExperience> experiences = const [],
    List<EducationEntry> educationEntries = const [],
    List<ProjectEntry> projects = const [],
    List<CustomSection> customSections = const [],
    Map<String, Uint8List> projectImages = const {},
  }) : skills = List.unmodifiable(skills.where((e) => e.isActive)),
       skillCategories = List.unmodifiable(skillCategories),
       languages = List.unmodifiable(languages.where((e) => e.isActive)),
       experiences = List.unmodifiable(experiences.where((e) => e.isActive)),
       educationEntries = List.unmodifiable(
         educationEntries.where((e) => e.isActive),
       ),
       projects = List.unmodifiable(projects.where((e) => e.isActive)),
       customSections = List.unmodifiable(
         customSections.where((e) => e.isActive),
       ),
       projectImages = Map.unmodifiable(projectImages);

  // ==================================================
  // SECTION: Grouped Skills
  // ==================================================

  /// Active skills grouped for the document. Configured categories keep their
  /// saved order, uncategorized skills follow without a heading. Profiles
  /// without categories keep the unchanged flat list.
  List<SkillGroup> get skillGroups => groupSkills(skills, skillCategories);
}
