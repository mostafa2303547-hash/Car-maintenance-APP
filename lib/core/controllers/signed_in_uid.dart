import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../services/auth_service.dart';
import 'selected_car_controller.dart';

/// For screens shown only when signed in: the uid to build their
/// repositories with (`context.read<Repositories>().car(context.signedInUid)`).
extension SignedInUid on BuildContext {
  String get signedInUid =>
      read<SelectedCarController>().uid ?? read<AuthService>().currentUid!;
}
