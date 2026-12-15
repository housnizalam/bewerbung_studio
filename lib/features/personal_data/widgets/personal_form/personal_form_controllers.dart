import 'package:flutter/material.dart';

import '../../models/personal_data.dart';

// ==================================================
// SECTION: Personal Form Controllers
// ==================================================

class PersonalFormControllers {
  final firstName = TextEditingController();
  final lastName = TextEditingController();
  final jobTitle = TextEditingController();
  final birthDate = TextEditingController();

  final street = TextEditingController();
  final postalCode = TextEditingController();
  final city = TextEditingController();
  final country = TextEditingController();

  final phone = TextEditingController();
  final email = TextEditingController();

  final website = TextEditingController();
  final linkedIn = TextEditingController();
  final github = TextEditingController();

  final summary = TextEditingController();

  // ==================================================
  // SECTION: Load Personal Data
  // ==================================================

  void loadFrom(PersonalData data) {
    firstName.text = data.firstName;
    lastName.text = data.lastName;
    jobTitle.text = data.jobTitle;

    street.text = data.street;
    postalCode.text = data.postalCode;
    city.text = data.city;
    country.text = data.country;

    phone.text = data.phone;
    email.text = data.email;

    website.text = data.website;
    linkedIn.text = data.linkedIn;
    github.text = data.github;

    summary.text = data.summary;
  }

  // ==================================================
  // SECTION: Convert Form to Personal Data
  // ==================================================

  PersonalData toPersonalData({
    required DateTime? birthDate,
    required String photoPath,
  }) {
    return PersonalData(
      firstName: firstName.text.trim(),
      lastName: lastName.text.trim(),
      jobTitle: jobTitle.text.trim(),
      birthDate: birthDate,

      street: street.text.trim(),
      postalCode: postalCode.text.trim(),
      city: city.text.trim(),
      country: country.text.trim(),

      phone: phone.text.trim(),
      email: email.text.trim(),

      website: website.text.trim(),
      linkedIn: linkedIn.text.trim(),
      github: github.text.trim(),

      summary: summary.text.trim(),
      photoPath: photoPath,
    );
  }

  // ==================================================
  // SECTION: Controller Disposal
  // ==================================================

  void dispose() {
    for (final controller in [
      firstName,
      lastName,
      jobTitle,
      birthDate,
      street,
      postalCode,
      city,
      country,
      phone,
      email,
      website,
      linkedIn,
      github,
      summary,
    ]) {
      controller.dispose();
    }
  }
}
