import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/shop.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/shop_form_controller.dart';
import '../widgets/shop_messages.dart';

/// Add shop and Edit shop (task 5.1). Route: AppRoutes.shopForm; the
/// argument is the [Shop] to edit, or nothing to add one.
class ShopFormView extends StatelessWidget {
  const ShopFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    return ChangeNotifierProvider(
      create: (context) {
        final uid = context.signedInUid;
        final repositories = context.read<Repositories>();
        return ShopFormController(
          shops: repositories.shop(uid),
          cars: repositories.car(uid),
          categories: repositories.category(uid),
          shop: argument is Shop ? argument : null,
        );
      },
      child: const ShopFormScreen(),
    );
  }
}

/// The shop form's UI. Reads [ShopFormController] from above.
class ShopFormScreen extends StatefulWidget {
  const ShopFormScreen({super.key});

  @override
  State<ShopFormScreen> createState() => _ShopFormScreenState();
}

class _ShopFormScreenState extends State<ShopFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _mapsUrl;
  final _mapsUrlFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final controller = context.read<ShopFormController>();
    _name = TextEditingController(text: controller.name);
    _mapsUrl = TextEditingController(text: controller.mapsUrl);
  }

  @override
  void dispose() {
    _name.dispose();
    _mapsUrl.dispose();
    _mapsUrlFocus.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!context.read<ShopFormController>().save()) return;
    final navigator = Navigator.of(context);
    // The form closes once the shop is saved, whatever happens after.
    try {
      showAppToast(context, AppLocalizations.of(context)!.shopSaved);
    } finally {
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final controller = context.read<ShopFormController>();
    final shop = controller.shop;
    if (shop == null) return;
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteShopTitle(shop.name),
      message: l10n.deleteShopMessage,
      confirmLabel: l10n.deleteShopConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted || !controller.delete()) return;
    showAppToast(context, l10n.shopDeleted);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<ShopFormController>();
    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: AppFormBar(
        title: controller.isEditing
            ? l10n.shopFormEditTitle
            : l10n.shopFormAddTitle,
        onSave: _save,
        saveTooltip: l10n.shopFormSave,
      ),
      form: [
        const SizedBox(height: AppSpace.s6),
        AppTextField(
          controller: _name,
          label: l10n.shopFieldName,
          onChanged: controller.updateName,
          errorText: l10n.shopFieldError(controller.nameError),
          textCapitalization: TextCapitalization.words,
          nextFocus: _mapsUrlFocus,
        ),
        const SizedBox(height: AppSpace.s4),
        AppTextField(
          controller: _mapsUrl,
          focusNode: _mapsUrlFocus,
          label: l10n.shopFieldMapsUrl,
          helperText: l10n.shopMapsUrlHelper,
          onChanged: controller.updateMapsUrl,
          errorText: l10n.shopFieldError(controller.mapsUrlError),
          keyboardType: TextInputType.url,
          autocorrect: false,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
        ),
        const SizedBox(height: AppSpace.s6),
        _WorksOnSection(controller: controller),
        if (controller.isEditing) ...[
          const SizedBox(height: AppSpace.s6),
          AppListGroup(
            children: [
              AppListRow(
                title: l10n.deleteShopButton,
                destructive: true,
                onTap: _delete,
              ),
            ],
          ),
        ],
      ],
      bottom: [AppPrimaryButton(label: l10n.shopFormSave, onPressed: _save)],
    );
  }
}

/// "What does this shop work on?": one tick box per category.
class _WorksOnSection extends StatelessWidget {
  const _WorksOnSection({required this.controller});

  final ShopFormController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpace.s2,
          ),
          child: Text(l10n.shopFieldWorksOn, style: textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpace.s2),
        if (controller.hasError)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppSpace.s2,
              end: AppSpace.s2,
              bottom: AppSpace.s2,
            ),
            child: Text(
              l10n.shopWorksOnLoadError,
              style: textTheme.bodyMedium?.copyWith(
                color: context.colors.inkMuted,
              ),
            ),
          ),
        if (controller.isLoading)
          const Padding(
            padding: EdgeInsetsDirectional.all(AppSpace.s4),
            child: Center(child: CircularProgressIndicator.adaptive()),
          )
        else
          AppListGroup(
            children: [
              for (final option in controller.worksOnOptions)
                AppListRow(
                  leading: CategoryIcon(option),
                  title: l10n.shopWorksOnName(option),
                  showChevron: false,
                  onTap: () => controller.toggleWorksOn(option),
                  trailing: Checkbox.adaptive(
                    value: controller.isWorksOn(option),
                    onChanged: (_) => controller.toggleWorksOn(option),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
