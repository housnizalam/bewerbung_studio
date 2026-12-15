// ==================================================
// SECTION: Personal Data Model
// ==================================================

class PersonalData {
  final String firstName;
  final String lastName;
  final String jobTitle;
  final DateTime? birthDate;

  final String street;
  final String postalCode;
  final String city;
  final String country;

  final String phone;
  final String email;

  final String website;
  final String linkedIn;
  final String github;

  final String summary;
  final String photoPath;

  // ==================================================
  // SECTION: Constructor
  // ==================================================

  const PersonalData({
    this.firstName = '',
    this.lastName = '',
    this.jobTitle = '',
    this.birthDate,
    this.street = '',
    this.postalCode = '',
    this.city = '',
    this.country = '',
    this.phone = '',
    this.email = '',
    this.website = '',
    this.linkedIn = '',
    this.github = '',
    this.summary = '',
    this.photoPath = '',
  });

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  String get fullName => '$firstName $lastName'.trim();

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory PersonalData.fromJson(Map<String, dynamic> json) {
    final birthDateValue = json['birthDate'] as String?;

    return PersonalData(
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      jobTitle: json['jobTitle'] as String? ?? '',

      birthDate: birthDateValue == null ? null : DateTime.parse(birthDateValue),

      street: json['street'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      city: json['city'] as String? ?? '',
      country: json['country'] as String? ?? '',

      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',

      website: json['website'] as String? ?? '',
      linkedIn: json['linkedIn'] as String? ?? '',
      github: json['github'] as String? ?? '',

      summary: json['summary'] as String? ?? '',
      photoPath: json['photoPath'] as String? ?? '',
    );
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'jobTitle': jobTitle,
      'birthDate': birthDate?.toIso8601String(),

      'street': street,
      'postalCode': postalCode,
      'city': city,
      'country': country,

      'phone': phone,
      'email': email,

      'website': website,
      'linkedIn': linkedIn,
      'github': github,

      'summary': summary,
      'photoPath': photoPath,
    };
  }

  // ==================================================
  // SECTION: Immutable Update
  // ==================================================

  PersonalData copyWith({
    String? firstName,
    String? lastName,
    String? jobTitle,
    DateTime? birthDate,
    bool clearBirthDate = false,

    String? street,
    String? postalCode,
    String? city,
    String? country,

    String? phone,
    String? email,

    String? website,
    String? linkedIn,
    String? github,

    String? summary,
    String? photoPath,
  }) {
    return PersonalData(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      jobTitle: jobTitle ?? this.jobTitle,

      birthDate: clearBirthDate ? null : birthDate ?? this.birthDate,

      street: street ?? this.street,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      country: country ?? this.country,

      phone: phone ?? this.phone,
      email: email ?? this.email,

      website: website ?? this.website,
      linkedIn: linkedIn ?? this.linkedIn,
      github: github ?? this.github,

      summary: summary ?? this.summary,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
