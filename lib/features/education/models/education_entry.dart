import '../../../shared/models/year_month.dart';

// ==================================================
// SECTION: Education Entry Data Model
// ==================================================

class EducationEntry {
  final String id;

  final String title;
  final String institution;
  final String location;

  final YearMonth startDate;
  final YearMonth? endDate;

  final String description;

  final bool isActive;

  EducationEntry({
    required this.id,
    required this.title,
    required this.institution,
    required this.startDate,
    this.endDate,
    this.location = '',
    this.description = '',
    this.isActive = true,
  }) {
    // SECTION: Required Field Validation

    if (title.trim().isEmpty) {
      throw ArgumentError('Education title must not be empty.');
    }

    if (institution.trim().isEmpty) {
      throw ArgumentError('Institution must not be empty.');
    }

    // SECTION: Date Range Validation

    if (endDate != null && endDate!.compareTo(startDate) < 0) {
      throw ArgumentError('End date must not be before start date.');
    }
  }

  // ==================================================
  // SECTION: Computed Properties
  // ==================================================

  bool get isCurrent => endDate == null;

  // ==================================================
  // SECTION: JSON Deserialization
  // ==================================================

  factory EducationEntry.fromJson(Map<String, dynamic> json) {
    final endDate = json['endDate'] as String?;

    try {
      return EducationEntry(
        id: json['id'] as String,

        title: json['title'] as String,

        institution: json['institution'] as String,

        location: json['location'] as String? ?? '',

        startDate: YearMonth.fromJson(json['startDate'] as String),

        endDate: endDate == null ? null : YearMonth.fromJson(endDate),

        description: json['description'] as String? ?? '',

        isActive: json['isActive'] as bool? ?? true,
      );
    } on ArgumentError catch (error) {
      throw FormatException('Invalid education entry: ${error.message}');
    }
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,

      'title': title,
      'institution': institution,
      'location': location,

      'startDate': startDate.toJson(),
      'endDate': endDate?.toJson(),

      'description': description,

      'isActive': isActive,
    };
  }

  // ==================================================
  // SECTION: Immutable Updates
  // ==================================================

  EducationEntry copyWith({
    String? id,

    String? title,
    String? institution,
    String? location,

    YearMonth? startDate,
    YearMonth? endDate,

    bool clearEndDate = false,

    String? description,

    bool? isActive,
  }) {
    if (clearEndDate && endDate != null) {
      throw ArgumentError('Cannot set and clear the end date simultaneously.');
    }

    return EducationEntry(
      id: id ?? this.id,

      title: title ?? this.title,

      institution: institution ?? this.institution,

      location: location ?? this.location,

      startDate: startDate ?? this.startDate,

      endDate: clearEndDate ? null : endDate ?? this.endDate,

      description: description ?? this.description,

      isActive: isActive ?? this.isActive,
    );
  }
}
