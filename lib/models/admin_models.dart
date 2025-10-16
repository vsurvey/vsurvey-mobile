import 'package:cloud_firestore/cloud_firestore.dart';

// Helper function to handle date parsing
DateTime _parseDate(dynamic dateValue) {
  if (dateValue is Timestamp) {
    return dateValue.toDate();
  } else if (dateValue is String) {
    return DateTime.parse(dateValue);
  }
  // Return a default value or throw an error if the type is unexpected
  return DateTime.now();
}

class ClientProfile {
  final String id;
  final String companyName;
  final String industry;
  final String size;
  final String phone;
  final String address;
  final String? logoUrl;
  final DateTime createdAt;

  ClientProfile({
    required this.id,
    required this.companyName,
    required this.industry,
    required this.size,
    required this.phone,
    required this.address,
    this.logoUrl,
    required this.createdAt,
  });

  factory ClientProfile.fromMap(Map<String, dynamic> map) {
    return ClientProfile(
      id: map['id'],
      companyName: map['company_name'],
      industry: map['industry'],
      size: map['size'],
      phone: map['phone'],
      address: map['address'],
      logoUrl: map['logo_url'],
      createdAt: _parseDate(map['created_at']),
    );
  }
}

class User {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String? profilePhoto;
  final String? gender;
  final String? city;
  final String? education;
  final bool isActive;
  final bool isProfileComplete;
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.name,
    this.phone,
    this.profilePhoto,
    this.gender,
    this.city,
    this.education,
    required this.isActive,
    required this.isProfileComplete,
    required this.createdAt,
  });

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      name: map['full_name'] ?? map['name'] ?? '',
      phone: map['phone'],
      profilePhoto: map['profile_photo'],
      gender: map['gender'],
      city: map['city'],
      education: map['education'],
      isActive: map['is_active'] ?? true,
      isProfileComplete: map['is_profile_complete'] ?? false,
      createdAt: _parseDate(map['created_at']),
    );
  }
}

class Question {
  final String id;
  final String text;
  final String type; // multiple_choice, text, rating, yes_no
  final List<String>? options;
  final DateTime createdAt;

  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options,
    required this.createdAt,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    List<String>? optionsList;
    if (map['options'] != null && (map['options'] as List).isNotEmpty) {
      final options = map['options'] as List;
      optionsList = options.map<String>((option) {
        if (option is String) {
          return option;
        } else if (option is Map<String, dynamic>) {
          return option['text'] ?? option.toString();
        }
        return option.toString();
      }).toList();
    }
    
    return Question(
      id: map['id'] ?? '',
      text: map['question_text'] ?? map['text'] ?? '',
      type: map['response_type'] ?? map['type'] ?? 'text',
      options: optionsList,
      createdAt: map['createdAt'] != null ? _parseDate(map['createdAt']) : 
                 (map['created_at'] != null ? _parseDate(map['created_at']) : DateTime.now()),
    );
  }
}

class Survey {
  final String id;
  final String title;
  final String? description;
  final List<String> questionIds;
  final bool isActive;
  final DateTime createdAt;

  Survey({
    required this.id,
    required this.title,
    this.description,
    required this.questionIds,
    required this.isActive,
    required this.createdAt,
  });

  factory Survey.fromMap(Map<String, dynamic> map) {
    return Survey(
      id: map['id'] ?? '',
      title: map['name'] ?? map['title'] ?? 'Untitled Survey',
      description: map['description'],
      questionIds: List<String>.from(map['questions'] ?? map['question_ids'] ?? []),
      isActive: map['is_active'] ?? true,
      createdAt: map['createdAt'] != null ? _parseDate(map['createdAt']) : 
                 (map['created_at'] != null ? _parseDate(map['created_at']) : DateTime.now()),
    );
  }
}

class SurveyAssignment {
  final String id;
  final String surveyId;
  final String userId;
  final String status; // active, inactive
  final DateTime assignedAt;

  SurveyAssignment({
    required this.id,
    required this.surveyId,
    required this.userId,
    required this.status,
    required this.assignedAt,
  });

  factory SurveyAssignment.fromMap(Map<String, dynamic> map) {
    return SurveyAssignment(
      id: map['id'],
      surveyId: map['survey_id'],
      userId: map['user_id'],
      status: map['status'],
      assignedAt: _parseDate(map['assigned_at']),
    );
  }
}