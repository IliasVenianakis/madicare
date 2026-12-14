/// Every notification id in one place, so medicine and doctor notifications
/// can never collide and every id fits in Android's 32-bit int.
class NotificationIds {
  NotificationIds._();

  static const String medicineChannel = 'medicine_channel';
  static const String doctorChannel = 'doctor_channel';

  /// Up to 1000 notifications per medicine: `id * 1000 + slot`.
  static const int slotsPerMedicine = 1000;

  static int medicineSlot(int medicineId, int slot) =>
      medicineId * slotsPerMedicine + slot;

  /// Group key used to cancel every reminder of one medicine.
  static String medicineGroup(int medicineId) => '$medicineId';

  static int refill(int medicineId) => 2050000000 + medicineId;

  static int appointment(int doctorId) => 2100000000 + doctorId;

  /// Appointment reminder id used by earlier builds (doctor id itself).
  static int legacyAppointment(int doctorId) => doctorId;
}

/// Keys of the payload attached to every dose notification.
class DosePayload {
  DosePayload._();

  static const kind = 'kind';
  static const dose = 'dose';
  static const user = 'user';
  static const medicineId = 'medicineId';
  static const doseIndex = 'doseIndex';

  static Map<String, String?> build(String user, int medicineId, int doseIndex) =>
      {kind: dose, DosePayload.user: user, DosePayload.medicineId: '$medicineId', DosePayload.doseIndex: '$doseIndex'};

  /// Returns (medicineId, doseIndex). Also accepts the short format
  /// `{'<medicineId>': '<doseIndex>'}`.
  static (int, int)? parse(Map<String, String?>? payload) {
    if (payload == null || payload.isEmpty) return null;
    final id = int.tryParse(payload[medicineId] ?? '');
    final index = int.tryParse(payload[doseIndex] ?? '');
    if (id != null && index != null) return (id, index);
    final legacyKey = payload.keys.first;
    final legacyId = int.tryParse(legacyKey);
    final legacyIndex = int.tryParse(payload[legacyKey] ?? '');
    if (legacyId != null && legacyIndex != null) return (legacyId, legacyIndex);
    return null;
  }
}
