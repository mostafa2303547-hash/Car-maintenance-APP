import 'package:flutter/services.dart' show rootBundle;

/// The list of common leaked passwords that sign up refuses.
abstract class CommonPasswords {
  /// The passwords in lowercase. An empty set when the list cannot be read.
  Future<Set<String>> load();
}

/// Reads assets/security/common-passwords.txt once and keeps it in memory.
/// Source and licence: assets/security/SOURCE.md.
class AssetCommonPasswords implements CommonPasswords {
  const AssetCommonPasswords();

  static const asset = 'assets/security/common-passwords.txt';
  static Set<String>? _cache;

  @override
  Future<Set<String>> load() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final text = await rootBundle.loadString(asset);
      return _cache = {
        for (final line in text.split('\n'))
          if (line.trim().isNotEmpty) line.trim().toLowerCase(),
      };
    } catch (_) {
      return const {};
    }
  }
}
