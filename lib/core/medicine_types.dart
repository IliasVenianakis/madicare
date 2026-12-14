/// The medicine types offered by the questionnaire, with their images.
class MedicineType {
  const MedicineType(this.name, this.imagePath);

  final String name;
  final String imagePath;

  static const pill = MedicineType('Pill', 'assets/images/choises/pill.png');
  static const injection =
      MedicineType('Injection', 'assets/images/choises/injection.png');
  static const solution =
      MedicineType('Solution (liquid)', 'assets/images/choises/liquid-drug.png');
  static const drops = MedicineType('Drops', 'assets/images/choises/drops.png');
  static const inhaler =
      MedicineType('Inhaler', 'assets/images/choises/inhaler.png');
  static const powder = MedicineType('Powder', 'assets/images/choises/dust.png');
  static const other = MedicineType('Other', 'assets/images/choises/other.png');

  /// Guesses the type from an RxTerms route ("Oral Pill", "Injectable", ...)
  /// and, if given, one strength ("500 mg Tab", "250 mg/5mL Susp", ...).
  /// Injections, inhalers and eye/ear drops are recognised by the route
  /// (their strength often just says "Soln"); otherwise the strength is
  /// checked first because it names the exact form (Tab, Susp, ...).
  /// Returns null when it cannot tell, so the user picks the type.
  static MedicineType? fromRxTerms(String route, [String strength = '']) {
    final byRoute = _fromText(route);
    if (byRoute == injection || byRoute == inhaler || byRoute == drops) {
      return byRoute;
    }
    return _fromText(strength) ?? byRoute;
  }

  static MedicineType? _fromText(String text) {
    final t = ' ${text.toLowerCase()} ';
    bool has(List<String> words) => words.any(t.contains);

    if (has(['inj', 'injectable', 'syringe', 'pen ', 'vial'])) return injection;
    if (has(['inhal', 'aerosol', ' aer ', 'nebul', ' mdi', ' dpi'])) {
      return inhaler;
    }
    if (has(['drop', 'ophthalmic', 'otic'])) return drops;
    if (has(['powder', ' pwd', 'granule', ' pack '])) return powder;
    if (has(['susp', 'soln', 'solution', 'syrup', 'liquid', 'elixir', ' oral sol'])) {
      return solution;
    }
    if (has([' tab', ' cap', 'pill', 'tablet', 'capsule', 'lozenge', ' odt'])) {
      return pill;
    }
    return null;
  }
}
