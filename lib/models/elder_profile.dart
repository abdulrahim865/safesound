class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final List<String> times; // e.g., ["8:00 AM", "8:00 PM"]

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.times,
  });

  factory Medication.fromMap(Map<String, dynamic> map) {
    return Medication(
      name: map['name'] ?? '',
      dosage: map['dosage'] ?? '',
      frequency: map['frequency'] ?? '',
      times: List<String>.from(map['times'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'times': times,
    };
  }
}

class ElderProfile {
  final String uid;
  final String name;
  final int age;
  final String? profileImageUrl;
  final String bloodType;
  final double weightLbs;
  final String height;
  final String allergies;
  final List<String> medicalConditions;
  final List<Medication> medications;
  final List<String> emergencyContacts; // phone numbers

  ElderProfile({
    required this.uid,
    required this.name,
    required this.age,
    this.profileImageUrl,
    required this.bloodType,
    required this.weightLbs,
    required this.height,
    required this.allergies,
    required this.medicalConditions,
    required this.medications,
    required this.emergencyContacts,
  });

  factory ElderProfile.fromMap(Map<String, dynamic> map, String uid) {
    return ElderProfile(
      uid: uid,
      name: map['name'] ?? '',
      age: map['age'] ?? 0,
      profileImageUrl: map['profileImageUrl'],
      bloodType: map['bloodType'] ?? 'Unknown',
      weightLbs: (map['weightLbs'] ?? 0).toDouble(),
      height: map['height'] ?? '',
      allergies: map['allergies'] ?? 'None',
      medicalConditions: List<String>.from(map['medicalConditions'] ?? []),
      medications: (map['medications'] as List<dynamic>?)
              ?.map((m) => Medication.fromMap(Map<String, dynamic>.from(m)))
              .toList() ??
          [],
      emergencyContacts: List<String>.from(map['emergencyContacts'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'profileImageUrl': profileImageUrl,
      'bloodType': bloodType,
      'weightLbs': weightLbs,
      'height': height,
      'allergies': allergies,
      'medicalConditions': medicalConditions,
      'medications': medications.map((m) => m.toMap()).toList(),
      'emergencyContacts': emergencyContacts,
    };
  }
}
