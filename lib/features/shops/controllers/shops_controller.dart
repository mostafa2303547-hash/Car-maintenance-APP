import 'dart:async';

import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:url_launcher/url_launcher.dart' as launcher;

import '../../../core/data/shop_repository.dart';
import '../../../core/models/shop.dart';

/// Opens a link outside the app; returns false when it could not.
typedef LinkOpener = Future<bool> Function(Uri link);

/// The Shops tab (task 5.4): the user's shops, sorted by name. A simple
/// list: no search, filters, ratings or favourites (CLAUDE.md).
class ShopsController extends ChangeNotifier {
  ShopsController(ShopRepository shops, {LinkOpener? openLink})
    : _openLink = openLink ?? _openInMapsApp {
    _subscription = shops.watchShops().listen(
      (list) => _set(() => _shops = list),
      onError: (Object error, StackTrace stackTrace) =>
          _set(() => _hasError = true),
    );
  }

  final LinkOpener _openLink;
  StreamSubscription<List<Shop>>? _subscription;
  List<Shop>? _shops;
  var _hasError = false;

  bool get isLoading => _shops == null && !_hasError;
  bool get hasError => _hasError;

  /// Sorted by name.
  List<Shop> get shops => _shops ?? const [];

  /// True when [shop] has a Maps link to open.
  static bool hasMapsLink(Shop shop) =>
      Uri.tryParse(shop.mapsUrl ?? '')?.hasScheme ?? false;

  /// Opens the shop's Google Maps link in the Maps app (or the browser).
  /// Returns false when the shop has no link or it could not be opened,
  /// so the view can say so.
  Future<bool> openMaps(Shop shop) async {
    if (!hasMapsLink(shop)) return false;
    try {
      return await _openLink(Uri.parse(shop.mapsUrl!));
    } on Object {
      return false;
    }
  }

  static Future<bool> _openInMapsApp(Uri link) =>
      launcher.launchUrl(link, mode: launcher.LaunchMode.externalApplication);

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
