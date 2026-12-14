import 'package:equatable/equatable.dart';

/// The signed-in user's profile.
class UserProfile extends Equatable {
  const UserProfile({
    required this.email,
    this.firebaseKey = '',
    required this.birthday,
    this.userName = '',
    this.passwordHash = '',
    this.name = '',
    this.surname = '',
    this.gender = '',
    this.imagePath = defaultImage,
    this.updatedAt = 0,
    this.dirty = false,
  });

  static const String defaultImage = 'assets/images/def_user.png';

  final String email;

  /// Id of the document in the Firestore `users` collection.
  final String firebaseKey;
  final DateTime birthday;
  final String userName;

  /// SHA-256 of the password, used for the offline login.
  final String passwordHash;
  final String name;
  final String surname;
  final String gender;
  final String imagePath;
  final int updatedAt;
  final bool dirty;

  UserProfile copyWith({
    String? email,
    String? firebaseKey,
    DateTime? birthday,
    String? userName,
    String? passwordHash,
    String? name,
    String? surname,
    String? gender,
    String? imagePath,
    int? updatedAt,
    bool? dirty,
  }) {
    return UserProfile(
      email: email ?? this.email,
      firebaseKey: firebaseKey ?? this.firebaseKey,
      birthday: birthday ?? this.birthday,
      userName: userName ?? this.userName,
      passwordHash: passwordHash ?? this.passwordHash,
      name: name ?? this.name,
      surname: surname ?? this.surname,
      gender: gender ?? this.gender,
      imagePath: imagePath ?? this.imagePath,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
    );
  }

  /// Local file format.
  Map<String, dynamic> toJson() => {
        'email': email,
        'userName': userName,
        'password': passwordHash,
        'birthday': birthday.toIso8601String(),
        'name': name,
        'surname': surname,
        'gender': gender,
        'imagePath': imagePath,
        'firebasekey': firebaseKey,
        'updatedAt': updatedAt,
        'dirty': dirty,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        email: json['email'] as String? ?? '',
        firebaseKey: json['firebasekey'] as String? ?? '',
        birthday: DateTime.tryParse(json['birthday'] as String? ?? '') ??
            DateTime(2000),
        userName: json['userName'] as String? ?? '',
        passwordHash: json['password'] as String? ?? '',
        name: json['name'] as String? ?? '',
        surname: json['surname'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        imagePath: (json['imagePath'] as String?)?.isNotEmpty == true
            ? json['imagePath'] as String
            : defaultImage,
        updatedAt: (json['updatedAt'] as num?)?.toInt() ?? 0,
        dirty: json['dirty'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [
        email,
        firebaseKey,
        birthday,
        userName,
        passwordHash,
        name,
        surname,
        gender,
        imagePath,
        updatedAt,
        dirty,
      ];
}
