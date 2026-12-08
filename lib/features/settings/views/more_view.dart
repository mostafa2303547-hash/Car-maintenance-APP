import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/controllers/theme_controller.dart';
import '../../../core/data/repositories.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/notification_permission.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/brand_wordmark.dart';
import '../../../l10n/app_localizations.dart';
import '../../cars/widgets/car_messages.dart';
import '../app_info.dart';
import '../controllers/more_controller.dart';

/// The More tab, titled Settings: profile, My cars, km per week, language,
/// notifications, appearance, About and Log out.
class MoreView extends StatelessWidget {
  const MoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final repositories = context.read<Repositories>();
        final uid = context.signedInUid;
        return MoreController(
          users: repositories.user(uid),
          cars: repositories.car(uid),
          authService: context.read<AuthService>(),
          language: context.read<LanguageController>(),
          theme: context.read<ThemeController>(),
          selectedCar: context.read<SelectedCarController>(),
          permission: context.read<NotificationPermission>(),
        );
      },
      child: const _MoreBody(),
    );
  }
}

class _MoreBody extends StatefulWidget {
  const _MoreBody();

  @override
  State<_MoreBody> createState() => _MoreBodyState();
}

class _MoreBodyState extends State<_MoreBody> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the phone's settings may have changed the permission.
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<MoreController>().refreshPermission(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _editName(MoreController controller) async {
    final l10n = AppLocalizations.of(context)!;
    await showAppTextDialog(
      context,
      title: l10n.editNameTitle,
      label: l10n.fieldName,
      saveLabel: l10n.saveButton,
      initialValue: controller.name,
      onSave: (text) {
        final error = controller.saveName(text);
        return error == MoreController.errorNameTooLong
            ? l10n.errorTooLong(MoreController.kMaxNameLength)
            : l10n.carFieldError(error);
      },
    );
  }

  Future<void> _changePassword(MoreController controller) async {
    final l10n = AppLocalizations.of(context)!;
    final email = controller.accountEmail;
    final send = await showAppConfirmDialog(
      context,
      title: l10n.changePasswordTitle,
      message: l10n.changePasswordMessage(email),
      confirmLabel: l10n.changePasswordSend,
    );
    if (!send || !mounted) return;
    final sent = await controller.sendPasswordChangeEmail();
    if (!mounted) return;
    showAppToast(
      context,
      sent ? l10n.changePasswordSent(email) : l10n.changePasswordFailed,
    );
  }

  Future<void> _editWeeklyKm(MoreController controller, int? current) async {
    final l10n = AppLocalizations.of(context)!;
    await showAppTextDialog(
      context,
      title: l10n.weeklyKmTitle,
      label: l10n.fieldWeeklyKm,
      helperText: l10n.weeklyKmHelper,
      saveLabel: l10n.saveButton,
      initialValue: current?.toString() ?? '',
      keyboardType: TextInputType.number,
      onSave: (text) => l10n.carFieldError(controller.saveWeeklyKm(text)),
    );
  }

  Future<void> _pickLanguage(MoreController controller, String current) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAppChoiceSheet<String>(
      context,
      title: l10n.languageTitle,
      selected: current,
      options: [('en', l10n.languageNameEn), ('ar', l10n.languageNameAr)],
    );
    if (picked != null) await controller.setLanguage(picked);
  }

  Future<void> _pickAppearance(
    MoreController controller,
    AppThemeMode current,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await showAppChoiceSheet<AppThemeMode>(
      context,
      title: l10n.appearanceTitle,
      selected: current,
      options: [
        (AppThemeMode.dark, l10n.themeDark),
        (AppThemeMode.light, l10n.themeLight),
        (AppThemeMode.system, l10n.themeSystem),
      ],
    );
    if (picked != null) await controller.setThemeMode(picked);
  }

  Future<void> _toggleNotifications(MoreController controller, bool on) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await controller.setNotifications(on);
    if (!mounted) return;
    switch (result) {
      case NotificationToggleResult.done:
        break;
      case NotificationToggleResult.denied:
        showAppToast(context, l10n.notificationsDenied);
      case NotificationToggleResult.needsSettings:
        final open = await showAppConfirmDialog(
          context,
          title: l10n.notificationsBlockedTitle,
          message: l10n.notificationsBlockedMessage,
          confirmLabel: l10n.openSettingsButton,
        );
        if (open) await controller.openNotificationSettings();
    }
  }

  Future<void> _logout(MoreController controller) async {
    final l10n = AppLocalizations.of(context)!;
    final done = await controller.logout();
    if (!mounted) return;
    if (!done) {
      showAppToast(context, l10n.logoutFailed);
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<MoreController>();
    final language = context.watch<LanguageController>().languageCode;
    final themeMode = context.watch<ThemeController>().mode;
    final selected = context.watch<SelectedCarController>();
    final car = selected.selectedCar;
    final ios = context.isCupertino;
    final c = context.colors;

    Widget tile(IconData icon) => AppIconTile(icon, small: ios);
    Widget? value(String text) => ios
        ? Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: c.inkMuted),
          )
        : null;

    final carsCount = l10n.carsCount(selected.cars.length);
    final weekly = car?.weeklyKm == null
        ? l10n.notSet
        : l10n.kmValue(formatNumber(car!.weeklyKm!, language));
    final languageName = language == 'ar'
        ? l10n.languageNameAr
        : l10n.languageNameEn;
    final appearance = switch (themeMode) {
      AppThemeMode.dark => l10n.themeDark,
      AppThemeMode.light => l10n.themeLight,
      AppThemeMode.system => l10n.themeSystem,
    };
    final blocked = controller.devicePermission == DevicePermission.blocked;

    final profile = AppListRow(
      leading: ios
          ? _Avatar(name: controller.name)
          : tile(Icons.person_rounded),
      title: controller.name.isEmpty ? l10n.fieldName : controller.name,
      subtitle: controller.accountEmail,
      onTap: () => _editName(controller),
    );
    // The sign-in email: shown, not edited here.
    final emailRow = AppListRow(
      leading: tile(Icons.mail_rounded),
      title: l10n.fieldEmail,
      subtitle: ios ? null : controller.accountEmail,
      trailing: value(controller.accountEmail),
      showChevron: false,
    );
    final changePassword = AppListRow(
      leading: tile(Icons.lock_reset_rounded),
      title: l10n.changePasswordTitle,
      onTap: () => _changePassword(controller),
    );

    return AppPage(
      title: l10n.settingsTitle,
      children: [
        AppListGroup(children: [profile, emailRow, changePassword]),
        const SizedBox(height: AppSpace.s4),
        AppListGroup(
          children: [
            AppListRow(
              leading: tile(Icons.directions_car_rounded),
              title: l10n.myCarsTitle,
              subtitle: ios ? null : carsCount,
              trailing: value('${selected.cars.length}'),
              onTap: () => Navigator.pushNamed(context, AppRoutes.carList),
            ),
            if (car != null)
              AppListRow(
                leading: tile(Icons.speed_rounded),
                title: l10n.weeklyKmTitle,
                subtitle: ios ? null : weekly,
                trailing: value(
                  car.weeklyKm == null
                      ? l10n.notSet
                      : formatNumber(car.weeklyKm!, language),
                ),
                onTap: () => _editWeeklyKm(controller, car.weeklyKm),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.s4),
        AppListGroup(
          children: [
            AppListRow(
              leading: tile(Icons.language_rounded),
              title: l10n.languageTitle,
              subtitle: ios ? null : languageName,
              trailing: value(languageName),
              onTap: () => _pickLanguage(controller, language),
            ),
            MergeSemantics(
              child: AppListRow(
                leading: tile(Icons.notifications_rounded),
                title: l10n.notificationsTitle,
                subtitle: blocked
                    ? l10n.notificationsBlocked
                    : (ios ? null : l10n.notificationsSubtitle),
                showChevron: false,
                onTap: () => _toggleNotifications(
                  controller,
                  !controller.notificationsOn,
                ),
                trailing: Switch.adaptive(
                  value: controller.notificationsOn,
                  activeTrackColor: ios ? c.ok : null,
                  onChanged: (on) => _toggleNotifications(controller, on),
                ),
              ),
            ),
            AppListRow(
              leading: tile(Icons.dark_mode_rounded),
              title: l10n.appearanceTitle,
              subtitle: ios ? null : appearance,
              trailing: value(appearance),
              onTap: () => _pickAppearance(controller, themeMode),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.s4),
        AppListGroup(
          children: [
            AppListRow(
              leading: AppIconImageTile(BrandAssets.appIcon, small: ios),
              title: l10n.aboutTitle,
              onTap: () => showAppMessageDialog(
                context,
                icon: const AppIconImageTile(BrandAssets.appIcon, size: 64),
                title: l10n.aboutTitle,
                message: l10n.aboutMessage(kAppVersion),
              ),
            ),
            AppListRow(
              leading: tile(Icons.logout_rounded),
              title: l10n.logoutTitle,
              destructive: true,
              onTap: () => _logout(controller),
            ),
            AppListRow(
              leading: tile(Icons.person_remove_rounded),
              title: l10n.deleteAccountTitle,
              destructive: true,
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.deleteAccount),
            ),
          ],
        ),
      ],
    );
  }
}

/// The iOS profile circle with the name's first letter.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final letter = name.trim().isEmpty ? '' : name.trim().characters.first;
    return ExcludeSemantics(
      child: Container(
        width: 48,
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: c.brandSoft, shape: BoxShape.circle),
        child: letter.isEmpty
            ? Icon(Icons.person_rounded, color: c.brandText)
            : Text(
                letter.toUpperCase(),
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(color: c.brandText),
              ),
      ),
    );
  }
}
