import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../navigation/personal_data_section.dart';
import '../widgets/personal_data_navigation.dart';
import '../widgets/personal_data_content.dart';
import '../../skills/pages/skills_page.dart';
import '../../languages/pages/languages_page.dart';
import '../../work_experience/pages/work_experience_page.dart';
import '../../education/pages/education_page.dart';
import '../../projects/pages/projects_page.dart';

// ==================================================
// SECTION: My Data Page
// ==================================================

class MyDataPage extends StatefulWidget {
  const MyDataPage({super.key});

  @override
  State<MyDataPage> createState() => _MyDataPageState();
}

class _MyDataPageState extends State<MyDataPage> {
  PersonalDataSection _selectedSection = PersonalDataSection.personal;

  // ==================================================
  // SECTION: Internal Navigation
  // ==================================================

  void _changeSection(PersonalDataSection section) {
    if (_selectedSection == section) return;

    setState(() {
      _selectedSection = section;
    });
  }

  // ==================================================
  // SECTION: Page Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spacingLg),

      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.formMaxWidth,
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              PersonalDataNavigation(
                selectedSection: _selectedSection,
                onSectionChanged: _changeSection,
              ),

              const SizedBox(height: AppDimensions.spacingLg),

              Expanded(child: _buildSectionContent(context)),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Section Content
  // ==================================================

  Widget _buildSectionContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_selectedSection == PersonalDataSection.personal) {
      return const PersonalDataContent();
    }

    if (_selectedSection == PersonalDataSection.skills) {
      return const SkillsPage();
    }

    if (_selectedSection == PersonalDataSection.languages) {
      return const LanguagesPage();
    }

    if (_selectedSection == PersonalDataSection.experience) {
      return const WorkExperiencePage();
    }

    if (_selectedSection == PersonalDataSection.education) {
      return const EducationPage();
    }

    if (_selectedSection == PersonalDataSection.projects) {
      return const ProjectsPage();
    }

    return _buildPlaceholder(
      context,
      title: _selectedSection.label(l10n),
      icon: _selectedSection.icon,
    );
  }

  // ==================================================
  // SECTION: Temporary Section Placeholder
  // ==================================================

  Widget _buildPlaceholder(
    BuildContext context, {
    required String title,
    required IconData icon,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.zero,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.spacingLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: AppDimensions.spacingXl * 2,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: AppDimensions.spacingMd),
              Text(
                title,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spacingSm),
              Text(
                l10n.comingSoon,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
