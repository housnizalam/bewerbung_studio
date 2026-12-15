import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:flutter_test/flutter_test.dart';

// ==================================================
// SECTION: Personal Data Model Tests
// ==================================================

void main() {
  // ==================================================
  // SECTION: Default Values Test
  // ==================================================

  test('Creates an empty personal profile', () {
    const profile = PersonalData();

    expect(profile.firstName, isEmpty);
    expect(profile.lastName, isEmpty);
    expect(profile.email, isEmpty);
    expect(profile.birthDate, isNull);
  });

  // ==================================================
  // SECTION: Full Name Test
  // ==================================================

  test('Returns the correct full name', () {
    const profile = PersonalData(firstName: 'Max', lastName: 'Mustermann');

    expect(profile.fullName, 'Max Mustermann');
  });

  // ==================================================
  // SECTION: JSON Round Trip Test
  // ==================================================

  test('Preserves personal data through JSON', () {
    final original = PersonalData(
      firstName: 'Max',
      lastName: 'Müller',
      jobTitle: 'Softwareentwickler',
      birthDate: DateTime(1995, 5, 15),
      street: 'Musterstraße 10',
      postalCode: '01234',
      city: 'Kassel',
      country: 'Deutschland',
      phone: '+49 123456789',
      email: 'max@example.com',
      website: 'https://example.com',
      linkedIn: 'linkedin-profile',
      github: 'github-profile',
      summary: 'Erfahrener Entwickler',
      photoPath: 'media/profile/photo.jpg',
    );

    final restored = PersonalData.fromJson(original.toJson());

    expect(restored.toJson(), equals(original.toJson()));
  });

  // ==================================================
  // SECTION: Missing JSON Fields Test
  // ==================================================

  test('Handles missing JSON fields', () {
    final profile = PersonalData.fromJson({'firstName': 'Max'});

    expect(profile.firstName, 'Max');
    expect(profile.lastName, isEmpty);
    expect(profile.birthDate, isNull);
  });

  // ==================================================
  // SECTION: CopyWith Test
  // ==================================================

  test('Updates a field without changing the original', () {
    const original = PersonalData(
      firstName: 'Max',
      jobTitle: 'Frontend Developer',
    );

    final updated = original.copyWith(jobTitle: 'Fullstack Developer');

    expect(original.jobTitle, 'Frontend Developer');

    expect(updated.jobTitle, 'Fullstack Developer');

    expect(updated.firstName, 'Max');
  });

  // ==================================================
  // SECTION: Clear Birth Date Test
  // ==================================================

  test('Allows removing an optional birth date', () {
    final original = PersonalData(birthDate: DateTime(1995, 5, 15));

    final updated = original.copyWith(clearBirthDate: true);

    expect(original.birthDate, isNotNull);
    expect(updated.birthDate, isNull);
  });

  // ==================================================
  // SECTION: Invalid Data Test
  // ==================================================

  test('Rejects an invalid birth date', () {
    expect(
      () => PersonalData.fromJson({'birthDate': 'invalid-date'}),
      throwsA(isA<FormatException>()),
    );
  });
}
