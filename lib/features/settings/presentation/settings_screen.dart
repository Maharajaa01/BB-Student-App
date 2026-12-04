import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/colors.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/context_ext.dart';
import '../../../core/widgets/states.dart';
import '../../auth/application/app_config.dart';
import '../../auth/application/session.dart';
import '../../auth/data/auth_models.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/change_password_form.dart';
import '../../shell/notification_permission.dart';
import '../application/locale.dart';
import '../application/theme_mode.dart';

final accountProvider = FutureProvider.autoDispose<AccountData>(
  (ref) => ref.watch(authRepositoryProvider).getAccount(),
);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final account = ref.watch(accountProvider);
    final version = ref.watch(packageInfoProvider);
    final support = account.value?.supportMobile ?? ref.watch(appConfigProvider).value?.supportMobile;

    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: RefreshIndicator.adaptive(
        onRefresh: () => ref.refresh(accountProvider.future),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Spacing.screen, 0, Spacing.screen, Spacing.xl),
          children: [
            if (account.value?.mobile != null)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.sm),
                child: Text(l.signedInAs(account.value!.mobile!), style: context.text.bodyMedium),
              ),
            SectionHeader(l.linkedChildren),
            switch (account) {
              AsyncValue(value: final a?) => AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < a.children.length; i++) ...[
                      if (i > 0) const Divider(indent: 16, endIndent: 16),
                      ListTile(
                        leading: ChildAvatar(child: a.children[i]),
                        title: Text(a.children[i].displayName),
                        subtitle: Text(
                          [
                            a.children[i].classLine,
                            a.children[i].relation,
                          ].where((s) => s?.isNotEmpty ?? false).join(' · '),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AsyncValue(hasError: true) => ErrorState(
                error: account.error,
                onRetry: () => ref.invalidate(accountProvider),
              ),
              _ => const ShimmerLoader(blocks: [72]),
            },
            SectionHeader(l.changePassword),
            AppCard(
              child: ChangePasswordForm(
                onChanged: (others) async {
                  if (context.mounted) {
                    context.showSnack(others > 0 ? l.passwordChangedOthers(others) : l.passwordChanged);
                  }
                  ref.invalidate(accountProvider);
                },
              ),
            ),
            SectionHeader(l.language),
            const _LanguagePicker(),
            SectionHeader(l.appearance),
            const _ThemePicker(),
            SectionHeader(l.notifications),
            const _NotificationToggle(),
            SectionHeader(l.signedInDevices),
            if (account.value != null)
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < account.value!.devices.length; i++) ...[
                      if (i > 0) const Divider(indent: 16, endIndent: 16),
                      _DeviceTile(device: account.value!.devices[i]),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: Spacing.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.devices_other_rounded),
              label: Text(l.signOutAllDevices),
              onPressed: () => _signOutEverywhere(context, ref),
            ),
            SectionHeader(l.help),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (support != null) ...[
                    ListTile(
                      leading: const Icon(Icons.call_outlined),
                      title: Text(l.callAcademy),
                      subtitle: Text(support),
                      onTap: () => launchUrl(Uri(scheme: 'tel', path: support)),
                    ),
                    const Divider(indent: 16, endIndent: 16),
                  ],
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l.privacyPolicy),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                    onTap: () => launchUrl(Uri.parse(AppConfig.privacyPolicyUrl), mode: LaunchMode.externalApplication),
                  ),
                  const Divider(indent: 16, endIndent: 16),
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: Text(l.appVersion),
                    subtitle: Text('${version.version} (${version.buildNumber})'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spacing.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: BrandColors.danger, foregroundColor: BrandColors.white),
              icon: const Icon(Icons.logout_rounded),
              label: Text(l.signOut),
              onPressed: () async {
                final ok = await confirmDialog(
                  context,
                  title: l.signOutConfirmTitle,
                  message: l.signOutConfirmBody,
                  confirmLabel: l.signOut,
                  destructive: true,
                );
                if (ok) await ref.read(sessionProvider.notifier).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOutEverywhere(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.signOutAllDevices,
      message: l.signOutAllConfirm,
      confirmLabel: l.signOutAll,
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref.read(authRepositoryProvider).logoutAllDevices();
      await ref.read(sessionProvider.notifier).signedOutEverywhere();
    } on ApiException catch (e) {
      if (context.mounted) context.showSnack(context.errorText(e));
    }
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.device});

  final DeviceSession device;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ios = device.platform?.toLowerCase() == 'ios';
    return ListTile(
      leading: Icon(ios ? Icons.phone_iphone_rounded : Icons.phone_android_rounded),
      title: Text(device.deviceName ?? l.unknownDevice),
      subtitle: Text(
        [
          if (device.appVersion != null) 'v${device.appVersion}',
          if (device.lastActive != null) l.lastActive(Fmt.dateTime(device.lastActive)),
        ].join(' · '),
      ),
      trailing: device.thisDevice ? Chip(label: Text(l.thisDevice)) : null,
    );
  }
}

class _LanguagePicker extends ConsumerWidget {
  const _LanguagePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(effectiveLocaleProvider).languageCode;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'en', label: Text('English')),
          ButtonSegment(value: 'ta', label: Text('தமிழ்')),
        ],
        selected: {current},
        showSelectedIcon: false,
        onSelectionChanged: (s) => ref.read(localeProvider.notifier).set(s.first),
      ),
    );
  }
}

class _ThemePicker extends ConsumerWidget {
  const _ThemePicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final mode = ref.watch(themeModeProvider);
    // Chips that wrap: a three-way split broke "Automatic" (and the longer
    // Tamil words) mid-word on small phones.
    return Wrap(
      spacing: Spacing.sm,
      runSpacing: Spacing.sm,
      children: [
        for (final (value, icon, label) in [
          (ThemeMode.system, Icons.brightness_auto_rounded, l.themeSystem),
          (ThemeMode.light, Icons.light_mode_rounded, l.themeLight),
          (ThemeMode.dark, Icons.dark_mode_rounded, l.themeDark),
        ])
          ChoiceChip(
            avatar: Icon(icon, size: 18),
            showCheckmark: false,
            label: Text(label),
            selected: mode == value,
            onSelected: (_) => ref.read(themeModeProvider.notifier).set(value),
          ),
      ],
    );
  }
}

class _NotificationToggle extends ConsumerStatefulWidget {
  const _NotificationToggle();

  @override
  ConsumerState<_NotificationToggle> createState() => _NotificationToggleState();
}

class _NotificationToggleState extends ConsumerState<_NotificationToggle> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final prefs = ref.read(appPrefsProvider);
    return AppCard(
      padding: EdgeInsets.zero,
      child: SwitchListTile.adaptive(
        title: Text(l.reachedHomeReminder),
        subtitle: Text(l.reachedHomeReminderHint),
        value: prefs.notificationsOn,
        onChanged: (on) async {
          await prefs.setNotificationsOn(on);
          if (!on) {
            await ref.read(notificationsProvider).cancelAll();
          } else if (context.mounted) {
            await askNotificationPermission(context, ref);
          }
          if (mounted) setState(() {});
        },
      ),
    );
  }
}
