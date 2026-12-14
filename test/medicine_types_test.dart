import 'package:flutter_test/flutter_test.dart';
import 'package:medicare/core/medicine_types.dart';

void main() {
  test('type from RxTerms route and strength', () {
    expect(MedicineType.fromRxTerms('Oral Pill', '500 mg Tab'), MedicineType.pill);
    expect(MedicineType.fromRxTerms('Oral Liquid', '250 mg/5mL Susp'),
        MedicineType.solution);
    expect(MedicineType.fromRxTerms('Injectable', '100 unt/mL Pen'),
        MedicineType.injection);
    expect(MedicineType.fromRxTerms('Ophthalmic', '0.5% Soln'), MedicineType.drops);
    expect(MedicineType.fromRxTerms('Inhalant', '90 mcg/actuat Inhal Aer'),
        MedicineType.inhaler);
    expect(MedicineType.fromRxTerms('Oral Pill'), MedicineType.pill);
    expect(MedicineType.fromRxTerms('Topical', '1% Cream'), isNull);
  });
}
