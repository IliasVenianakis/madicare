import 'package:equatable/equatable.dart';

import '../../core/dates.dart';
import 'syncable.dart';

/// A doctor saved by the user.
class Doctor extends Equatable implements Syncable<Doctor> {
  const Doctor({
    required this.id,
    required this.owner,
    required this.name,
    required this.surname,
    this.phoneNumber = 0,
    this.postalCode = 0,
    this.streetNumber = 0,
    this.street = '',
    this.imagePath = 'assets/images/doctorImages/docIcon1.png',
    this.city = '',
    this.mail = '',
    this.job = '',
    required this.appointmentDate,
    this.updatedAt = 0,
    this.dirty = true,
  });

  @override
  final int id;
  @override
  final String owner;
  final String name;
  final String surname;
  final int phoneNumber;
  final int postalCode;
  final int streetNumber;
  final String street;
  final String imagePath;
  final String city;
  final String mail;
  final String job;

  /// [kNoEndDate] means "no appointment".
  final DateTime appointmentDate;

  @override
  final int updatedAt;
  @override
  final bool dirty;

  bool get hasAppointment => !isNoEndDate(appointmentDate);

  Doctor copyWith({
    int? id,
    String? owner,
    String? name,
    String? surname,
    int? phoneNumber,
    int? postalCode,
    int? streetNumber,
    String? street,
    String? imagePath,
    String? city,
    String? mail,
    String? job,
    DateTime? appointmentDate,
    int? updatedAt,
    bool? dirty,
  }) {
    return Doctor(
      id: id ?? this.id,
      owner: owner ?? this.owner,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      postalCode: postalCode ?? this.postalCode,
      streetNumber: streetNumber ?? this.streetNumber,
      street: street ?? this.street,
      imagePath: imagePath ?? this.imagePath,
      city: city ?? this.city,
      mail: mail ?? this.mail,
      job: job ?? this.job,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  @override
  Doctor touched(int timestampMs) =>
      copyWith(updatedAt: timestampMs, dirty: true);

  @override
  Doctor synced() => copyWith(dirty: false);

  Map<String, dynamic> toFirestore() => {
        'id': id,
        'currentUser': owner,
        'city': city,
        'imagePath': imagePath,
        'mail': mail,
        'name': name,
        'phoneNumber': phoneNumber,
        'postalCode': postalCode,
        'street': street,
        'streetNumber': streetNumber,
        'surname': surname,
        'job': job,
        'appointmentDate': appointmentDate.toIso8601String(),
        'updatedAt': updatedAt,
      };

  Map<String, dynamic> toJson() => {...toFirestore(), 'dirty': dirty};

  factory Doctor.fromJson(Map<String, dynamic> json) =>
      _fromMap(json, owner: json['currentUser'] as String? ?? '');

  factory Doctor.fromFirestore(Map<String, dynamic> data, String owner) =>
      _fromMap(data, owner: owner).synced();

  static Doctor _fromMap(Map<String, dynamic> m, {required String owner}) {
    return Doctor(
      id: _int(m['id']),
      owner: owner,
      name: m['name'] as String? ?? '',
      surname: m['surname'] as String? ?? '',
      phoneNumber: _int(m['phoneNumber']),
      // 'postCode' accepted as an alternative key.
      postalCode: _int(m['postalCode'] ?? m['postCode']),
      streetNumber: _int(m['streetNumber']),
      street: m['street'] as String? ?? '',
      imagePath: (m['imagePath'] as String?)?.isNotEmpty == true
          ? m['imagePath'] as String
          : 'assets/images/doctorImages/docIcon1.png',
      city: m['city'] as String? ?? '',
      mail: m['mail'] as String? ?? '',
      job: m['job'] as String? ?? '',
      appointmentDate: (m['appointmentDate'] is String
              ? DateTime.tryParse(m['appointmentDate'] as String)
              : null) ??
          kNoEndDate,
      updatedAt: _int(m['updatedAt']),
      dirty: m['dirty'] as bool? ?? true,
    );
  }

  @override
  List<Object?> get props => [
        id,
        owner,
        name,
        surname,
        phoneNumber,
        postalCode,
        streetNumber,
        street,
        imagePath,
        city,
        mail,
        job,
        appointmentDate,
        updatedAt,
        dirty,
      ];
}

int _int(Object? v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  if (v is String) return int.tryParse(v) ?? 0;
  return 0;
}
