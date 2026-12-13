import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/controllers/language_controller.dart';
import '../../../core/controllers/selected_car_controller.dart';
import '../../../core/controllers/signed_in_uid.dart';
import '../../../core/data/repositories.dart';
import '../../../core/models/car.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/adaptive/adaptive.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/car_form_controller.dart';
import '../widgets/car_messages.dart';

/// The route argument of [CarFormView].
class CarFormArgs {
  const CarFormArgs({this.car, this.firstCar = false});

  /// The car to edit; null to add one.
  final Car? car;

  /// "Add your first car" after sign up: no close button, and saving goes
  /// to Home.
  final bool firstCar;
}

/// Add car and Edit car. Route: AppRoutes.carForm, argument [CarFormArgs].
class CarFormView extends StatelessWidget {
  const CarFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as CarFormArgs? ??
        const CarFormArgs();
    return ChangeNotifierProvider(
      create: (context) => CarFormController(
        context.read<Repositories>().car(context.signedInUid),
        editing: args.car,
      ),
      child: _CarForm(args: args),
    );
  }
}

class _CarForm extends StatefulWidget {
  const _CarForm({required this.args});

  final CarFormArgs args;

  @override
  State<_CarForm> createState() => _CarFormState();
}

class _CarFormState extends State<_CarForm> {
  final _name = TextEditingController();
  final _odometer = TextEditingController();
  final _weeklyKm = TextEditingController();
  final _odometerFocus = FocusNode();
  final _weeklyFocus = FocusNode();
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final car = widget.args.car;
    if (_filled || car == null) return;
    // Editing: show the car's own values.
    _filled = true;
    final language = context.read<LanguageController>().languageCode;
    _name.text = car.name;
    _odometer.text = formatNumber(car.currentOdometer, language);
    _weeklyKm.text = car.weeklyKm?.toString() ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _odometer.dispose();
    _weeklyKm.dispose();
    _odometerFocus.dispose();
    _weeklyFocus.dispose();
    super.dispose();
  }

  /// True once the car is saved: a second tap while the form closes must
  /// not save it twice or close the screen under it.
  bool _saved = false;

  void _save() {
    if (_saved) return;
    FocusScope.of(context).unfocus();
    final controller = context.read<CarFormController>();
    final id = controller.save(
      name: _name.text,
      odometer: _odometer.text,
      weeklyKm: _weeklyKm.text,
    );
    if (id == null) return;
    _saved = true;
    final navigator = Navigator.of(context);
    final l10n = AppLocalizations.of(context)!;
    // The form closes once the car is saved, whatever happens after.
    try {
      if (!controller.isEditing) {
        context.read<SelectedCarController>().select(id);
      }
      if (!widget.args.firstCar) showAppToast(context, l10n.carSaved);
    } finally {
      if (widget.args.firstCar) {
        navigator.pushNamedAndRemoveUntil(AppRoutes.main, (_) => false);
      } else {
        navigator.pop(id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller = context.watch<CarFormController>();
    final ios = context.isCupertino;
    final editing = controller.isEditing;
    final intro = Text(
      l10n.carFormIntro,
      style: (ios ? AppText.iosBody : Theme.of(context).textTheme.bodyLarge)
          ?.copyWith(color: context.colors.inkMuted),
    );

    return AppFormScaffold(
      horizontalPadding: AppSpace.s4,
      top: widget.args.firstCar
          ? AppScreenTitle(
              title: l10n.emptyCarTitle,
              subtitle: l10n.carFormIntro,
            )
          : AppFormBar(
              title: editing ? l10n.carFormEditTitle : l10n.carFormAddTitle,
              onSave: _save,
              saveTooltip: l10n.saveTooltip,
            ),
      form: [
        if (!widget.args.firstCar) ...[
          const SizedBox(height: AppSpace.s4),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpace.s2,
            ),
            child: intro,
          ),
        ],
        const SizedBox(height: AppSpace.s6),
        AppTextField(
          controller: _name,
          label: l10n.fieldCarName,
          errorText: l10n.carFieldError(controller.nameError),
          textCapitalization: TextCapitalization.words,
          nextFocus: editing ? _weeklyFocus : _odometerFocus,
          onFocusLost: () => controller.checkName(_name.text),
        ),
        const SizedBox(height: AppSpace.s4),
        AppTextField(
          controller: _odometer,
          focusNode: _odometerFocus,
          label: l10n.fieldOdometer,
          readOnly: editing,
          helperText: editing ? l10n.odometerReadOnlyHelper : null,
          errorText: l10n.carFieldError(controller.odometerError),
          keyboardType: TextInputType.number,
          nextFocus: _weeklyFocus,
          onFocusLost: () => controller.checkOdometer(_odometer.text),
        ),
        const SizedBox(height: AppSpace.s4),
        AppTextField(
          controller: _weeklyKm,
          focusNode: _weeklyFocus,
          label: l10n.fieldWeeklyKm,
          helperText: l10n.weeklyKmHelper,
          errorText: l10n.carFieldError(controller.weeklyKmError),
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          onFocusLost: () => controller.checkWeeklyKm(_weeklyKm.text),
        ),
      ],
      bottom: [AppPrimaryButton(label: l10n.saveCarButton, onPressed: _save)],
    );
  }
}
