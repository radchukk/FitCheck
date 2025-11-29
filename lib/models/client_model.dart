class Client {
  final int? id;
  final int trainerId;
  final String firstName;
  final String lastName;
  final String notes;
  final String? photoPath;
  final String gender;
  final DateTime? birthDate;

  Client({
    this.id,
    required this.trainerId,
    required this.firstName,
    required this.lastName,
    this.notes = '',
    this.photoPath,
    this.gender = 'male',
    this.birthDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trainerId': trainerId,
      'firstName': firstName,
      'lastName': lastName,
      'notes': notes,
      'photoPath': photoPath,
      'gender': gender,
      'birthDate': birthDate?.toIso8601String(),
    };
  }

  factory Client.fromMap(Map<String, dynamic> map) {
    return Client(
      id: map['id'],
      trainerId: map['trainerId'],
      firstName: map['firstName'],
      lastName: map['lastName'],
      notes: map['notes'] ?? '',
      photoPath: map['photoPath'],
      gender: map['gender'] ?? 'male',
      birthDate: map['birthDate'] != null ? DateTime.parse(map['birthDate']) : null,
    );
  }
}