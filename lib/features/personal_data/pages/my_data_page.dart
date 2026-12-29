import '../../certificates/pages/certificates_page.dart';

import 'package:flutter/material.dart';

import '../../../core/theme/app_dimensions.dart';
import '../../custom_sections/pages/custom_sections_page.dart';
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
  final PersonalDataSection initialSection;
  final GlobalKey? personalFormKey;
  const MyDataPage({
    super.key,
    this.initialSection = PersonalDataSection.personal,
    this.personalFormKey,
  });

  @override
  State<MyDataPage> createState() => _MyDataPageState();
}

class _MyDataPageState extends State<MyDataPage> {
  late PersonalDataSection _selectedSection = widget.initialSection;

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

              Expanded(child: _buildSectionContent()),
            ],
          ),
        ),
      ),
    );
  }

  // ==================================================
  // SECTION: Section Content
  // ==================================================

  Widget _buildSectionContent() => switch (_selectedSection) {
    PersonalDataSection.personal => PersonalDataContent(
      formKey: widget.personalFormKey,
    ),
    PersonalDataSection.skills => const SkillsPage(),
    PersonalDataSection.languages => const LanguagesPage(),
    PersonalDataSection.experience => const WorkExperiencePage(),
    PersonalDataSection.education => const EducationPage(),
    PersonalDataSection.projects => const ProjectsPage(),
    PersonalDataSection.certificates => const CertificatesPage(),
    PersonalDataSection.customSections => const CustomSectionsPage(),
  };
}
