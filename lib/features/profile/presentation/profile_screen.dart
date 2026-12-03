import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/style_color.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../home/application/children.dart';
import '../data/profile_models.dart';

final profileProvider = AsyncNotifierProvider.family<EndpointNotifier<ProfileData>, Cached<ProfileData>, String>(
  (student) => EndpointNotifier(Endpoints.profile, ProfileData.fromJson, student: student),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final child = ref.watch(selectedChildProvider);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(header: true, child: Text(l.tabProfile, style: context.text.headlineMedium)),
            ),
            IconButton(
              tooltip: l.settings,
              onPressed: () => context.push(Routes.settings),
              icon: const Icon(Icons.settings_outlined),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        const ChildSwitcher(),
      ],
    );
    if (child == null) {
      return SafeArea(
        bottom: false,
        child: ListView(padding: const EdgeInsets.all(Spacing.screen), children: [header]),
      );
    }
    return SafeArea(
      bottom: false,
      child: CachedBody<ProfileData>(
        value: ref.watch(profileProvider(child.id)),
        onRefresh: () => ref.read(profileProvider(child.id).notifier).refresh(),
        header: header,
        builder: (context, p) {
          final c = p.student ?? child;
          return [
            const SizedBox(height: Spacing.sm),
            AppCard(
              child: Row(
                children: [
                  ChildAvatar(child: c, size: 72),
                  const SizedBox(width: Spacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.displayName, style: context.text.titleLarge),
                        Text(p.admissionNumber ?? c.id, style: context.text.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          [p.standard ?? c.standard, p.batch ?? c.batch].whereType<String>().join(' · '),
                          style: context.text.bodyMedium,
                        ),
                        if (p.temporaryBatch) ...[
                          const SizedBox(height: 6),
                          StatusChip(label: l.temporaryBatch, style: StatusStyle.warning, dense: true),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (p.timings.isNotEmpty) ...[
              SectionHeader(l.classTimings),
              AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Column(
                  children: [
                    for (var i = 0; i < p.timings.length; i++) ...[
                      if (i > 0) const Divider(),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(child: Text(p.timings[i].day ?? '', style: context.text.bodyMedium)),
                            Text(
                              '${Fmt.time(p.timings[i].start)} – ${Fmt.time(p.timings[i].end)}',
                              style: context.text.titleSmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            SectionHeader(l.details),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  InfoRow(
                    label: l.dateOfBirth,
                    value: p.dateOfBirth == null
                        ? null
                        : [Fmt.date(p.dateOfBirth), if (p.age != null) l.ageYears(p.age!)].join(' · '),
                  ),
                  InfoRow(label: l.bloodGroup, value: p.bloodGroup),
                  InfoRow(label: l.school, value: p.school),
                  InfoRow(label: l.group, value: p.group),
                  InfoRow(label: l.academicYear, value: p.academicYear),
                  InfoRow(label: l.admissionDate, value: p.admissionDate == null ? null : Fmt.date(p.admissionDate)),
                  InfoRow(label: l.address, value: [p.address, p.area].whereType<String>().join(', ')),
                  InfoRow(label: l.skills, value: p.skills),
                  InfoRow(label: l.achievements, value: p.achievements),
                ],
              ),
            ),
            if (p.contacts.isNotEmpty) ...[
              SectionHeader(l.contactsOnFile),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < p.contacts.length; i++) ...[
                      if (i > 0) const Divider(indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: Text(p.contacts[i].name ?? p.contacts[i].relation ?? ''),
                        subtitle: Text(
                          [p.contacts[i].relation, p.contacts[i].mobile, p.contacts[i].occupation]
                              .whereType<String>()
                              .join(' · '),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (p.updateNote != null) ...[
              const SizedBox(height: Spacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: context.appColors.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p.updateNote!, style: context.text.bodySmall)),
                ],
              ),
            ],
            const SizedBox(height: Spacing.md),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: Text(l.homeLocation),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(Routes.homeLocation),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined),
                    title: Text(l.settings),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push(Routes.settings),
                  ),
                ],
              ),
            ),
          ];
        },
      ),
    );
  }
}
