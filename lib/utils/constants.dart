class Constants {
  /// Canonical species list used throughout the app.
  static const List<String> species = [
    'Cattle',
    'Horses',
    'Sheep',
    'Goats',
    'Pigs',
    'Bison',
    'Llamas',
    'Alpacas',
    'Other',
  ];

  /// Lowercase species for filtering and comparisons.
  static const List<String> speciesLower = [
    'cattle',
    'horses',
    'sheep',
    'goats',
    'pigs',
    'bison',
    'llamas',
    'alpacas',
    'other',
  ];

  /// Supported weight units.
  static const List<String> weightUnits = [
    'lbs',
    'kg',
  ];

  /// App name.
  static const String appName = 'Ranch Ledger';

  /// Default sale terms.
  static const String defaultTerms =
      'Livestock sold as-is with no warranties expressed or implied. '
      'Buyer assumes responsibility upon transfer of ownership.';

  /// Tag colors supported in the UI.
  static const List<String> tagColors = [
    'Red',
    'Blue',
    'Green',
    'Yellow',
    'Orange',
    'Purple',
    'Pink',
    'White',
    'Black',
    'None',
    'Other',
  ];

  /// Group names used throughout the app.
  static const String groupSold = 'Sold';
  static const String groupDead = 'Dead';
}