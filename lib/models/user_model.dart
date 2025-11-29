class User {
  final int? id;
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String? photoPath;
  final double? weight;
  final double? height;
  final DateTime? birthDate;
  final String? specialization;
  final String? gender;

  User({
    this.id,
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    this.photoPath,
    this.weight,
    this.height,
    this.birthDate,
    this.specialization,
    this.gender,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'photoPath': photoPath,
      'weight': weight,
      'height': height,
      'birthDate': birthDate?.toIso8601String(),
      'specialization': specialization,
      'gender': gender,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      password: map['password'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      photoPath: map['photoPath'],
      weight: map['weight'],
      height: map['height'],
      birthDate: map['birthDate'] != null ? DateTime.parse(map['birthDate']) : null,
      specialization: map['specialization'],
      gender: map['gender'],
    );
  }
}