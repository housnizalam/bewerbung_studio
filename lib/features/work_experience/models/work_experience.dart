import '../../../shared/models/year_month.dart';

// ==================================================
// SECTION: Work Experience Data Model
// ==================================================

class WorkExperience {
  final String id;

  final String jobTitle;
  final String company;
  final String location;

  final YearMonth startDate;
  final YearMonth? endDate;

  final String description;

  final bool isActive;

  WorkExperience({
    required this.id,
    required this.jobTitle,
    required this.company,
    required this.startDate,
    this.endDate,
    this.location = '',
    this.description = '',
    this.isActive = true,
  }) {
    // SECTION: Required Field Validation

    if (jobTitle.trim().isEmpty) {
      throw ArgumentError('Job title must not be empty.');
    }

    if (company.trim().isEmpty) {
      throw ArgumentError('Company must not be empty.');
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

  factory WorkExperience.fromJson(Map<String, dynamic> json) {
    final endDate = json['endDate'] as String?;

    try {
      return WorkExperience(
        id: json['id'] as String,

        jobTitle: json['jobTitle'] as String,

        company: json['company'] as String,

        location: json['location'] as String? ?? '',

        startDate: YearMonth.fromJson(json['startDate'] as String),

        endDate: endDate == null ? null : YearMonth.fromJson(endDate),

        description: json['description'] as String? ?? '',

        isActive: json['isActive'] as bool? ?? true,
      );
    } on ArgumentError catch (error) {
      throw FormatException('Invalid work experience: ${error.message}');
    }
  }

  // ==================================================
  // SECTION: JSON Serialization
  // ==================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,

      'jobTitle': jobTitle,
      'company': company,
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

  WorkExperience copyWith({
    String? id,

    String? jobTitle,
    String? company,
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

    return WorkExperience(
      id: id ?? this.id,

      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      location: location ?? this.location,

      startDate: startDate ?? this.startDate,

      endDate: clearEndDate ? null : endDate ?? this.endDate,

      description: description ?? this.description,

      isActive: isActive ?? this.isActive,
    );
  }
}
