import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/child.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/surfaces.dart';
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
        loading: const ShimmerLoader(blocks: [220, 84, 160, 120]),
        builder: (context, p) {
          final c = p.student ?? child;
          final sections = <Widget>[
            _Hero(child: c, profile: p),
            if (_QuickFacts.hasAny(p)) _QuickFacts(profile: p),
            if (p.timings.isNotEmpty) ...[SectionHeader(l.classTimings), _Timings(timings: p.timings)],
            if (_About.hasAny(p)) ...[SectionHeader(l.aboutStudent), _About(profile: p)],
            if (_splitList(p.skills).isNotEmpty || _splitList(p.achievements).isNotEmpty)
              _Talents(skills: _splitList(p.skills), achievements: _splitList(p.achievements)),
            if (p.contacts.isNotEmpty) ...[SectionHeader(l.contactsOnFile), _Contacts(contacts: p.contacts)],
            SectionHeader(l.quickLinks),
            const _Shortcuts(),
            if (p.updateNote != null) ...[
              const SizedBox(height: Spacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 18, color: context.palette.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p.updateNote!, style: context.text.bodySmall)),
                ],
              ),
            ],
          ];
          return [
            const SizedBox(height: Spacing.sm),
            for (var i = 0; i < sections.length; i++) Entrance(index: i, child: sections[i]),
          ];
        },
      ),
    );
  }
}

/// "Chess, Drawing\nSinging" -> ["Chess", "Drawing", "Singing"].
List<String> _splitList(String? text) =>
    (text ?? '').split(RegExp(r'[,\n;•]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

/// The child's own gradient (the same pair as their avatar), with the photo
/// in a white ring, their name and class.
class _Hero extends StatelessWidget {
  const _Hero({required this.child, required this.profile});

  final Child child;
  final ProfileData profile;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final chips = <(IconData, String)>[
      if ((profile.standard ?? child.standard) != null) (Icons.school_rounded, (profile.standard ?? child.standard)!),
      if ((profile.batch ?? child.batch) != null) (Icons.groups_2_rounded, (profile.batch ?? child.batch)!),
      if (profile.group != null) (Icons.category_rounded, profile.group!),
    ];

    return Semantics(
      container: true,
      label: [child.displayName, profile.admissionNumber, ...chips.map((c) => c.$2)].whereType<String>().join(', '),
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.lg),
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: p.inkGradient,
              ),
            ),
            child: Stack(
              children: [
                // Soft golden rings behind the photo, echoing the academy brand.
                for (final (d, a) in [(300.0, 0.10), (220.0, 0.14), (150.0, 0.18)])
                  Positioned(
                    right: -d / 3,
                    top: -d / 3,
                    child: Container(
                      width: d,
                      height: d,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: p.highlighter.withValues(alpha: a * 1.9), width: 1.5),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.lg, Spacing.md, Spacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: ChildAvatar(child: child, size: 84),
                          ),
                          const SizedBox(width: Spacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  child.displayName,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: Fonts.display,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 24,
                                    height: 1.15,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _Pill(
                                  icon: Icons.badge_rounded,
                                  text: profile.admissionNumber ?? child.id,
                                  strong: true,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (chips.isNotEmpty || profile.temporaryBatch) ...[
                        const SizedBox(height: Spacing.md),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final (icon, text) in chips) _Pill(icon: icon, text: text),
                            if (profile.temporaryBatch) _Pill(icon: Icons.swap_horiz_rounded, text: l.temporaryBatch),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// White glass pill on the hero gradient.
class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: strong ? 0.26 : 0.18),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Age, blood group and academic year as three small tiles.
class _QuickFacts extends StatelessWidget {
  const _QuickFacts({required this.profile});

  final ProfileData profile;

  static bool hasAny(ProfileData p) =>
      p.age != null || p.dateOfBirth != null || p.bloodGroup != null || p.academicYear != null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final age = profile.age;
    final tiles = [
      if (age != null || profile.dateOfBirth != null)
        _FactTile(
          icon: Icons.cake_rounded,
          hue: p.purple,
          value: age != null ? (int.tryParse(age) != null ? l.ageYears(age) : age) : Fmt.shortDate(profile.dateOfBirth),
          label: profile.dateOfBirth != null ? Fmt.date(profile.dateOfBirth) : l.dateOfBirth,
        ),
      if (profile.bloodGroup != null)
        _FactTile(icon: Icons.water_drop_rounded, hue: p.red, value: profile.bloodGroup!, label: l.bloodGroup),
      if (profile.academicYear != null)
        _FactTile(icon: Icons.calendar_month_rounded, hue: p.blue, value: profile.academicYear!, label: l.academicYear),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(width: Spacing.sm),
              Expanded(child: tiles[i]),
            ],
          ],
        ),
      ),
    );
  }
}

class _FactTile extends StatelessWidget {
  const _FactTile({required this.icon, required this.hue, required this.value, required this.label});

  final IconData icon;
  final Color hue;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(12),
      radius: Radii.md,
      semanticLabel: '$label, $value',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconBadge(icon: icon, hue: hue, size: 34),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, maxLines: 1, style: context.text.titleMedium),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(color: context.palette.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _Timings extends StatelessWidget {
  const _Timings({required this.timings});

  final List<ClassTiming> timings;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < timings.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 52, color: p.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: p.tint(p.blue), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      _dayShort(timings[i].day),
                      style: context.text.labelMedium?.copyWith(color: p.ink(p.blue), fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(timings[i].day ?? '', style: context.text.bodyMedium)),
                  Icon(Icons.schedule_rounded, size: 16, color: p.textTertiary),
                  const SizedBox(width: 6),
                  Text('${Fmt.time(timings[i].start)} – ${Fmt.time(timings[i].end)}', style: context.text.titleSmall),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// "Monday" -> "Mon", "All Days" -> "All".
  static String _dayShort(String? day) {
    final d = (day ?? '').trim();
    if (d.isEmpty) return '–';
    final first = d.split(RegExp(r'\s+')).first;
    return first.length <= 3 ? first : first.substring(0, 3);
  }
}

/// School, admission date and address, each with its own coloured icon.
class _About extends StatelessWidget {
  const _About({required this.profile});

  final ProfileData profile;

  static String? _address(ProfileData p) {
    final s = [p.address, p.area].whereType<String>().join(', ');
    return s.isEmpty ? null : s;
  }

  static bool hasAny(ProfileData p) => p.school != null || p.admissionDate != null || _address(p) != null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final rows = [
      if (profile.school != null) (Icons.apartment_rounded, p.purple, l.school, profile.school!),
      if (profile.admissionDate != null)
        (Icons.how_to_reg_rounded, p.green, l.admissionDate, Fmt.date(profile.admissionDate)),
      if (_address(profile) != null) (Icons.place_rounded, p.orange, l.address, _address(profile)!),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 52, color: p.hairline),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconBadge(icon: rows[i].$1, hue: rows[i].$2, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(rows[i].$3, style: context.text.labelMedium?.copyWith(color: p.textSecondary)),
                        const SizedBox(height: 2),
                        Text(rows[i].$4, style: context.text.bodyLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Skills as chips; achievements with a trophy each.
class _Talents extends StatelessWidget {
  const _Talents({required this.skills, required this.achievements});

  final List<String> skills;
  final List<String> achievements;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (skills.isNotEmpty) ...[
          SectionHeader(l.skills),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in skills)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: p.tint(p.purple), borderRadius: BorderRadius.circular(Radii.pill)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded, size: 14, color: p.ink(p.purple)),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(s, style: context.text.labelLarge?.copyWith(color: p.ink(p.purple))),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        if (achievements.isNotEmpty) ...[
          SectionHeader(l.achievements),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 6),
            child: Column(
              children: [
                for (var i = 0; i < achievements.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 48, color: p.hairline),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        IconBadge(icon: Icons.emoji_events_rounded, hue: p.yellow, size: 36),
                        const SizedBox(width: 12),
                        Expanded(child: Text(achievements[i], style: context.text.bodyLarge)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Contacts extends StatelessWidget {
  const _Contacts({required this.contacts});

  final List<Contact> contacts;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < contacts.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 72, color: p.hairline),
            Builder(
              builder: (context) {
                final c = contacts[i];
                final name = c.name ?? c.relation ?? '';
                final hues = childHues(name);
                return Padding(
                  padding: const EdgeInsets.fromLTRB(Spacing.md, 10, 8, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: hues),
                        ),
                        child: Text(
                          Fmt.initials(name),
                          style: const TextStyle(
                            fontFamily: Fonts.display,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                if (c.relation != null && c.relation != name)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: p.tint(p.blue),
                                      borderRadius: BorderRadius.circular(Radii.pill),
                                    ),
                                    child: Text(
                                      c.relation!,
                                      style: context.text.labelSmall?.copyWith(color: p.ink(p.blue)),
                                    ),
                                  ),
                                if (c.mobile != null)
                                  Text(c.mobile!, style: context.text.bodySmall?.copyWith(color: p.textSecondary)),
                              ],
                            ),
                            if (c.occupation != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  c.occupation!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodySmall?.copyWith(color: p.textTertiary),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (c.mobile != null)
                        IconButton.filledTonal(
                          tooltip: l.callContact(name),
                          onPressed: () => launchUrl(Uri(scheme: 'tel', path: c.mobile)),
                          style: IconButton.styleFrom(
                            backgroundColor: p.tint(p.green),
                            foregroundColor: p.ink(p.green),
                          ),
                          icon: const Icon(Icons.call_rounded, size: 20),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Four tiles to the pages a parent reaches from here.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final items = [
      (Icons.home_rounded, p.blue, l.homeLocation, Routes.homeLocation),
      (Icons.verified_rounded, p.green, l.reachedHomeHistory, Routes.history),
      (Icons.receipt_long_rounded, p.orange, l.receipts, Routes.receipts),
      (Icons.settings_rounded, p.textSecondary, l.settings, Routes.settings),
    ];
    Widget tile((IconData, Color, String, String) e) => AppSurface(
      onTap: () => context.push(e.$4),
      padding: const EdgeInsets.all(12),
      radius: Radii.md,
      semanticLabel: e.$3,
      child: ExcludeSemantics(
        child: Row(
          children: [
            IconBadge(icon: e.$1, hue: e.$2, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(e.$3, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.text.titleSmall),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        for (var row = 0; row < items.length; row += 2) ...[
          if (row > 0) const SizedBox(height: Spacing.sm),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: tile(items[row])),
                const SizedBox(width: Spacing.sm),
                Expanded(child: tile(items[row + 1])),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
