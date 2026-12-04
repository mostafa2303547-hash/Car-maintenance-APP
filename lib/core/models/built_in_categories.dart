/// The 6 built-in categories, defined in code (not stored). `part.category`
/// and `repair.category` hold one of these keys, a custom category id, or
/// [other] (repairs only). Display names come from the ARB files.
abstract final class BuiltInCategories {
  static const oilFilter = 'oilFilter';
  static const tyres = 'tyres';
  static const brakes = 'brakes';
  static const motorService = 'motorService';
  static const suspension = 'suspension';
  static const electricalAc = 'electricalAc';

  /// Repairs only: a repair that fits no category.
  static const other = 'other';

  /// In the order the category grid shows them.
  static const all = [
    oilFilter,
    tyres,
    brakes,
    motorService,
    suspension,
    electricalAc,
  ];
}
