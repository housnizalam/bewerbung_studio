import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimensions.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_list_header.dart';
import '../../certificates/providers/certificates_provider.dart';
import '../../custom_sections/providers/custom_sections_provider.dart';
import '../../education/providers/education_provider.dart';
import '../../languages/providers/languages_provider.dart';
import '../../personal_data/navigation/personal_data_section.dart';
import '../../projects/providers/projects_provider.dart';
import '../../skills/providers/skills_provider.dart';
import '../../work_experience/providers/work_experience_provider.dart';

typedef _Counts = ({int total, int active});

class DashboardDataOverview extends ConsumerWidget {
  final ValueChanged<PersonalDataSection> onSection;

  const DashboardDataOverview({super.key, required this.onSection});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final cards = <(PersonalDataSection, AsyncValue<_Counts>)>[
      (
        PersonalDataSection.skills,
        ref.watch(
          skillsProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedSkills.length,
                active: state.activeSavedSkills.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.languages,
        ref.watch(
          languagesProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedLanguages.length,
                active: state.activeSavedLanguages.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.experience,
        ref.watch(
          workExperienceProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedExperiences.length,
                active: state.activeSavedExperiences.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.education,
        ref.watch(
          educationProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedEntries.length,
                active: state.activeSavedEntries.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.projects,
        ref.watch(
          projectsProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedProjects.length,
                active: state.activeSavedProjects.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.certificates,
        ref.watch(
          certificatesProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedCertificates.length,
                active: state.activeSavedCertificates.length,
              ),
            ),
          ),
        ),
      ),
      (
        PersonalDataSection.customSections,
        ref.watch(
          customSectionsProvider.select(
            (value) => value.whenData(
              (state) => (
                total: state.savedCustomSections.length,
                active: state.activeSavedCustomSections.length,
              ),
            ),
          ),
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.myData, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppDimensions.spacingSm),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = AppDimensions.spacingSm;
            final columns = math.max(
              1,
              ((constraints.maxWidth + gap) /
                      (AppDimensions.dashboardDataCardWidth + gap))
                  .floor(),
            );
            final rows = (cards.length / columns).ceil();
            final base = cards.length ~/ rows;
            final extra = cards.length % rows;
            var offset = 0;
            return Column(
              children: [
                for (var row = 0; row < rows; row++) ...[
                  if (row > 0) const SizedBox(height: gap),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (
                          var column = 0;
                          column < base + (row < extra ? 1 : 0);
                          column++
                        ) ...[
                          if (column > 0) const SizedBox(width: gap),
                          Expanded(child: _card(cards[offset++])),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _card((PersonalDataSection, AsyncValue<_Counts>) card) => _DataCard(
    key: ValueKey(card.$1),
    section: card.$1,
    counts: card.$2,
    onTap: () => onSection(card.$1),
  );
}

class _DataCard extends StatelessWidget {
  final PersonalDataSection section;
  final AsyncValue<_Counts> counts;
  final VoidCallback onTap;

  const _DataCard({
    super.key,
    required this.section,
    required this.counts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListHeader(title: section.label(l10n), icon: section.icon),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingLg,
                vertical: AppDimensions.spacingSm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: counts.when(
                      data: (value) => Semantics(
                        label: l10n.dashboardDataCount(
                          value.total,
                          value.active,
                        ),
                        excludeSemantics: true,
                        child: Wrap(
                          spacing: AppDimensions.spacingMd,
                          runSpacing: AppDimensions.spacingXs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  value.total.toString(),
                                  style: theme.textTheme.headlineMedium,
                                ),
                                const SizedBox(width: AppDimensions.spacingXs),
                                Text(
                                  l10n.skillsTotal,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.success.withValues(alpha: .10),
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusSm,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppDimensions.spacingSm,
                                  vertical: AppDimensions.spacingXs,
                                ),
                                child: Text(
                                  '${value.active} ${l10n.skillsActive}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      loading: () => Text(
                        l10n.dashboardLoading,
                        style: theme.textTheme.bodySmall,
                      ),
                      error: (_, _) => Text(
                        l10n.dashboardCountsUnavailable,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spacingXs),
                  const Icon(
                    Icons.chevron_right,
                    size: AppDimensions.iconSize,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
