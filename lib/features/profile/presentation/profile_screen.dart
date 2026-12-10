import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/child.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/ist.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../../design/animations/entrance.dart';
import '../../../design/components/surfaces.dart';
import '../../home/application/children.dart';
import '../data/profile_models.dart';
import 'profile_animations.dart';

final profileProvider = AsyncNotifierProvider.family<EndpointNotifier<ProfileData>, Cached<ProfileData>, String>(
  (student) => EndpointNotifier(Endpoints.profile, ProfileData.fromJson, student: student),
);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.palette;
    final child = ref.watch(selectedChildProvider);
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            IconBadge(icon: Icons.person_rounded, hue: p.highlighter, size: 40),
            const SizedBox(width: 12),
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
        child: _Constrained(
          child: ListView(padding: const EdgeInsets.all(Spacing.screen), children: [header]),
        ),
      );
    }
    return SafeArea(
      bottom: false,
      child: _Constrained(
        child: CachedBody<ProfileData>(
          value: ref.watch(profileProvider(child.id)),
          onRefresh: () => ref.read(profileProvider(child.id).notifier).refresh(),
          header: header,
          loading: const ShimmerLoader(blocks: [220, 128, 84, 160]),
          builder: (context, data) {
            final c = data.student ?? child;
            final sections = <Widget>[
              _ProfileHero(child: c, profile: data),
              if (_BirthdayCard.canShow(data)) _BirthdayCard(profile: data),
              if (_SecondaryFacts.hasAny(data)) _SecondaryFacts(profile: data),
              if (data.timings.isNotEmpty) ...[SectionHeader(l.classTimings), _Timings(timings: data.timings)],
              if (_About.hasAny(data)) ...[SectionHeader(l.aboutStudent), _About(profile: data)],
              if (_splitList(data.skills).isNotEmpty || _splitList(data.achievements).isNotEmpty)
                _Talents(skills: _splitList(data.skills), achievements: _splitList(data.achievements)),
              SectionHeader(l.quickLinks),
              _Shortcuts(reachedHome: c.reachedHomeEnabled),
              if (data.updateNote != null) _UpdateNote(note: data.updateNote!),
            ];
            return [
              AnimatedSwitcher(
                duration: Motion.of(context, Motion.normal),
                child: KeyedSubtree(
                  key: ValueKey(c.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: Spacing.xs),
                      for (var i = 0; i < sections.length; i++) Entrance(index: i, child: sections[i]),
                    ],
                  ),
                ),
              ),
            ];
          },
        ),
      ),
    );
  }
}

class _Constrained extends StatelessWidget {
  const _Constrained({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: Spacing.maxContentWidth),
        child: child,
      ),
    );
  }
}

/// "Chess, Drawing\nSinging" -> ["Chess", "Drawing", "Singing"].
List<String> _splitList(String? text) =>
    (text ?? '').split(RegExp(r'[,\n;•]')).map((s) => s.trim()).where((s) => s.isNotEmpty).toList();

/// Ink hero card with an animated orbital halo around the student's photo,
/// their name, admission badge, and class/batch pills.
class _ProfileHero extends StatefulWidget {
  const _ProfileHero({required this.child, required this.profile});

  final Child child;
  final ProfileData profile;

  @override
  State<_ProfileHero> createState() => _ProfileHeroState();
}

class _ProfileHeroState extends State<_ProfileHero> with SingleTickerProviderStateMixin {
  late final AnimationController _bgGlow = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.enabled(context)) {
      if (!_bgGlow.isAnimating) _bgGlow.repeat();
    } else {
      _bgGlow.stop();
    }
  }

  @override
  void dispose() {
    _bgGlow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final child = widget.child;
    final profile = widget.profile;
    final hues = childHues(child.displayName);
    final chips = <(IconData, String)>[
      if ((profile.standard ?? child.standard) != null) (Icons.school_rounded, (profile.standard ?? child.standard)!),
      if ((profile.batch ?? child.batch) != null) (Icons.groups_2_rounded, (profile.batch ?? child.batch)!),
      if (profile.group != null) (Icons.category_rounded, profile.group!),
    ];

    return Semantics(
      container: true,
      label: [child.displayName, profile.admissionNumber, ...chips.map((c) => c.$2)].whereType<String>().join(', '),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Radii.hero),
            boxShadow: p.isDark ? null : AppSurface.softShadow(p),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.hero),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: p.inkGradient,
                ),
                border: Border.all(color: p.highlighter.withValues(alpha: 0.24)),
                borderRadius: BorderRadius.circular(Radii.hero),
              ),
              child: Stack(
                children: [
                  // Softly breathing golden brand rings in the corner.
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _bgGlow,
                      builder: (context, _) {
                        final pulse = 0.85 + 0.15 * math.sin(_bgGlow.value * math.pi * 2);
                        return CustomPaint(
                          painter: _HeroBackdropPainter(
                            gold: p.highlighter,
                            pulse: pulse,
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Spacing.md, Spacing.md, Spacing.md, Spacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StudentPhotoHalo(
                              accent: p.highlighter,
                              secondary: hues.first,
                              avatarSize: 78,
                              frameSize: 104,
                              child: ChildAvatar(child: child, size: 78),
                            ),
                            const SizedBox(width: 12),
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
                                      fontSize: 23,
                                      height: 1.15,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _HeroPill(
                                    icon: Icons.badge_rounded,
                                    text: profile.admissionNumber ?? child.id,
                                    goldAccent: p.highlighter,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (chips.isNotEmpty || profile.temporaryBatch) ...[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              for (final (icon, text) in chips) _HeroPill(icon: icon, text: text),
                              if (profile.temporaryBatch)
                                _HeroPill(icon: Icons.swap_horiz_rounded, text: l.temporaryBatch),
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
      ),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  const _HeroBackdropPainter({required this.gold, required this.pulse});

  final Color gold;
  final double pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.96, size.height * 0.08);
    for (final (radius, alpha) in [(150.0, 0.16), (110.0, 0.22), (74.0, 0.28)]) {
      canvas.drawCircle(
        center,
        radius * (0.97 + 0.03 * pulse),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = gold.withValues(alpha: alpha * pulse),
      );
    }
  }

  @override
  bool shouldRepaint(_HeroBackdropPainter old) => old.pulse != pulse || old.gold != gold;
}

/// Glass pill on the dark hero gradient.
class _HeroPill extends StatelessWidget {
  const _HeroPill({required this.icon, required this.text, this.goldAccent});

  final IconData icon;
  final String text;
  final Color? goldAccent;

  @override
  Widget build(BuildContext context) {
    final accented = goldAccent != null;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accented ? goldAccent!.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.pill),
        border: Border.all(
          color: accented ? goldAccent!.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accented ? goldAccent : Colors.white),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Featured Birthday & Age card with the animated Birthday Cake.
class _BirthdayCard extends StatelessWidget {
  const _BirthdayCard({required this.profile});

  final ProfileData profile;

  static bool canShow(ProfileData p) => p.age != null || p.dateOfBirth != null;

  static int _daysUntilBirthday(DateTime dob, DateTime today) {
    DateTime birthdayInYear(int year) {
      final isLeap = (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
      final day = (dob.month == 2 && dob.day == 29 && !isLeap) ? 28 : dob.day;
      return DateTime(year, dob.month, day);
    }

    var next = birthdayInYear(today.year);
    if (next.isBefore(today)) {
      next = birthdayInYear(today.year + 1);
    }
    return DateTime.utc(next.year, next.month, next.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final dob = profile.dateOfBirth;
    final age = profile.age;
    final today = Ist.today();
    final daysLeft = dob != null ? _daysUntilBirthday(dob, today) : null;
    final isBirthdayToday = daysLeft == 0;

    final primaryText = age != null
        ? (int.tryParse(age) != null ? l.ageYears(age) : age)
        : Fmt.shortDate(dob);
    final dobText = dob != null ? Fmt.date(dob) : l.dateOfBirth;
    final countdownText = switch (daysLeft) {
      null => null,
      0 => l.birthdayToday,
      1 => l.birthdayTomorrow,
      final d => l.birthdayInDays(d),
    };

    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: AppSurface(
        padding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 14),
        radius: Radii.card,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: p.isDark
              ? [const Color(0xFF1A161F), const Color(0xFF1D1910)]
              : [const Color(0xFFFFFBF0), const Color(0xFFF6F2FF)],
        ),
        borderColor: p.highlighter.withValues(alpha: isBirthdayToday ? 0.72 : 0.34),
        semanticLabel: [
          if (isBirthdayToday) l.happyBirthday,
          primaryText,
          dobText,
          countdownText,
        ].whereType<String>().join(', '),
        child: ExcludeSemantics(
          child: Row(
            children: [
              BirthdayCakeAnimation(size: 86, isBirthdayToday: isBirthdayToday),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isBirthdayToday) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: p.highlighter,
                          borderRadius: BorderRadius.circular(Radii.pill),
                        ),
                        child: Text(
                          l.happyBirthday,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium?.copyWith(
                            color: p.onHighlighter,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        primaryText,
                        maxLines: 1,
                        style: context.text.titleLarge?.copyWith(
                          fontFamily: Fonts.display,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.cake_outlined, size: 15, color: p.ink(p.purple)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dobText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(color: p.textSecondary),
                          ),
                        ),
                      ],
                    ),
                    if (countdownText != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isBirthdayToday ? p.highlighter.withValues(alpha: 0.22) : p.tint(p.purple),
                          borderRadius: BorderRadius.circular(Radii.pill),
                        ),
                        child: Text(
                          countdownText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelMedium?.copyWith(
                            color: isBirthdayToday ? p.ink(p.yellow) : p.ink(p.purple),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Blood group and academic year tiles below the birthday card.
class _SecondaryFacts extends StatelessWidget {
  const _SecondaryFacts({required this.profile});

  final ProfileData profile;

  static bool hasAny(ProfileData p) => p.bloodGroup != null || p.academicYear != null;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final tiles = [
      if (profile.bloodGroup != null)
        _FactTile(icon: Icons.water_drop_rounded, hue: p.red, value: profile.bloodGroup!, label: l.bloodGroup),
      if (profile.academicYear != null)
        _FactTile(icon: Icons.calendar_month_rounded, hue: p.blue, value: profile.academicYear!, label: l.academicYear),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.sm),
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
        child: Row(
          children: [
            IconBadge(icon: icon, hue: hue, size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                  Expanded(
                    child: Text(
                      timings[i].day ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: p.surfaceSunken,
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.schedule_rounded, size: 14, color: p.textSecondary),
                          const SizedBox(width: 5),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '${Fmt.time(timings[i].start)} – ${Fmt.time(timings[i].end)}',
                                maxLines: 1,
                                style: context.text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ],
                      ),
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
                  decoration: BoxDecoration(
                    color: p.tint(p.purple),
                    borderRadius: BorderRadius.circular(Radii.pill),
                    border: Border.all(color: p.purple.withValues(alpha: 0.22)),
                  ),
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

/// Tiles to the pages a parent reaches from here, two per row. The home pin
/// and history only matter while Reached Home is on for this student.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({this.reachedHome = true});

  final bool reachedHome;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.palette;
    final items = [
      if (reachedHome) ...[
        (Icons.home_rounded, p.blue, l.homeLocation, Routes.homeLocation),
        (Icons.verified_rounded, p.green, l.reachedHomeHistory, Routes.history),
      ],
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

class _UpdateNote extends StatelessWidget {
  const _UpdateNote({required this.note});

  final String note;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.md),
      child: AppSurface(
        color: p.surfaceSunken,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        radius: Radii.md,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: p.textSecondary),
            const SizedBox(width: 8),
            Expanded(child: Text(note, style: context.text.bodySmall?.copyWith(color: p.textSecondary))),
          ],
        ),
      ),
    );
  }
}
