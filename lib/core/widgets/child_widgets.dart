import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart' show ImageRenderMethodForWeb;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../design/components/press_scale.dart';
import '../../design/components/surfaces.dart';
import '../../features/home/application/children.dart';
import '../api/api_client.dart';
import '../api/interceptors.dart';
import '../data/child.dart';
import '../data/providers.dart';
import '../utils/formatters.dart';
import 'context_ext.dart';

/// The student's photo (a protected endpoint, so the token goes along),
/// falling back to initials.
class ChildAvatar extends ConsumerWidget {
  const ChildAvatar({super.key, required this.child, this.size = 40});

  final Child child;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final initials = _Initials(name: child.displayName, size: size);
    final photo = child.photo;
    final token = ref.watch(secureStoreProvider).token;
    if (photo == null || token == null) return initials;
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: ApiClient.absolute(photo),
        cacheKey: 'photo:${child.id}',
        httpHeaders: {tokenHeader: token},
        // On web the default loads through an <img> tag, which cannot send the
        // token header, so the server refuses the photo. Fetch it instead.
        imageRenderMethodForWeb: ImageRenderMethodForWeb.HttpGet,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
        placeholder: (_, _) => initials,
        errorWidget: (_, _, _) => initials,
        fadeInDuration: const Duration(milliseconds: 150),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, required this.size});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hues = childHues(name);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: hues),
      ),
      child: Text(
        Fmt.initials(name),
        style: TextStyle(
          fontFamily: Fonts.display,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
          color: Colors.white,
        ),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

/// A stable pair of hues per child, so siblings are told apart at a glance.
List<Color> childHues(String key) {
  const pairs = [
    [Color(0xFF3B6CF0), Color(0xFF7A4CE0)],
    [Color(0xFFF07A2B), Color(0xFFE0457B)],
    [Color(0xFF14A37F), Color(0xFF2F8FE0)],
    [Color(0xFF8A4CE0), Color(0xFFE04CA8)],
  ];
  final sum = key.codeUnits.fold<int>(0, (a, c) => a + c);
  return pairs[sum % pairs.length];
}

/// Horizontal chips (photo + first name + standard) at the top of each tab.
/// With one child it is a plain header.
class ChildSwitcher extends ConsumerWidget {
  const ChildSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final children = ref.watch(childListProvider);
    final selected = ref.watch(selectedChildProvider);
    if (children.isEmpty || selected == null) return const SizedBox.shrink();

    if (children.length == 1) {
      return Padding(
        padding: const EdgeInsets.only(bottom: Spacing.sm),
        child: Semantics(
          label: context.l10n.childHeaderSemantics(selected.displayName, selected.classLine),
          excludeSemantics: true,
          child: Row(
            children: [
              _Ringed(color: context.palette.primary, child: ChildAvatar(child: selected, size: 44)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(selected.displayName, style: context.text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (selected.classLine.isNotEmpty)
                      Text(selected.classLine, style: context.text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: Spacing.sm),
      child: SizedBox(
        height: 64,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: children.length,
          separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
          itemBuilder: (context, i) {
            final c = children[i];
            final isSelected = c.id == selected.id;
            return _ChildChip(
              child: c,
              selected: isSelected,
              onTap: () {
                if (!isSelected) HapticFeedback.selectionClick();
                ref.read(selectedChildIdProvider.notifier).select(c.id);
              },
            );
          },
        ),
      ),
    );
  }
}

/// A thin coloured ring around an avatar.
class _Ringed extends StatelessWidget {
  const _Ringed({required this.child, required this.color});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: color, width: 2)),
      child: child,
    );
  }
}

class _ChildChip extends StatelessWidget {
  const _ChildChip({required this.child, required this.selected, required this.onTap});

  final Child child;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.ink(p.primary) : p.textPrimary;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15);
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.childChipSemantics(child.displayName, child.standard ?? ''),
      excludeSemantics: true,
      child: PressScale(
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.normal),
          curve: Motion.standard,
          decoration: BoxDecoration(
            color: selected ? p.tint(p.primary) : p.surface,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: selected ? p.primary.withValues(alpha: 0.6) : p.hairline, width: selected ? 1.5 : 1),
            boxShadow: selected || p.isDark ? null : AppSurface.softShadow(p),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ChildAvatar(child: child, size: 42),
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(child.firstName, style: context.text.titleSmall?.copyWith(color: fg), textScaler: scaler),
                        if (child.standard != null)
                          Text(
                            child.standard!,
                            style: context.text.labelSmall?.copyWith(
                              color: selected ? p.ink(p.primary).withValues(alpha: 0.8) : p.textSecondary,
                            ),
                            textScaler: scaler,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
