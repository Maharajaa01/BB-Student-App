import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_network_image_platform_interface/cached_network_image_platform_interface.dart' show ImageRenderMethodForWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/colors.dart';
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
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: BrandColors.mint, shape: BoxShape.circle),
      child: Text(
        Fmt.initials(name),
        style: TextStyle(
          fontFamily: Fonts.display,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.38,
          color: BrandColors.onMint,
        ),
        textScaler: TextScaler.noScaling,
      ),
    );
  }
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
              ChildAvatar(child: selected, size: 44),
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
        height: 60,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: children.length,
          separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
          itemBuilder: (context, i) {
            final c = children[i];
            final isSelected = c.id == selected.id;
            return _ChildChip(
              child: c,
              selected: isSelected,
              onTap: () => ref.read(selectedChildIdProvider.notifier).select(c.id),
            );
          },
        ),
      ),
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
    final fg = selected ? BrandColors.onMint : context.colors.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.childChipSemantics(child.displayName, child.standard ?? ''),
      excludeSemantics: true,
      child: Material(
        color: selected ? BrandColors.mint : context.appColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
          side: BorderSide(color: selected ? BrandColors.mint : context.appColors.hairline),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ChildAvatar(child: child, size: 40),
                const SizedBox(width: 10),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.firstName,
                      style: context.text.titleSmall?.copyWith(color: fg),
                      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                    ),
                    if (child.standard != null)
                      Text(
                        child.standard!,
                        style: context.text.labelSmall?.copyWith(
                          color: selected ? BrandColors.onMint : context.appColors.textSecondary,
                        ),
                        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.15),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
