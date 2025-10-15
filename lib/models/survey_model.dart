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

class Survey {
  final String id;
  final String title;
  final List<String> questionIDs;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  Survey({
    required this.id,
    required this.title,
    required this.questionIDs,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Survey.fromMap(Map<String, dynamic> map) {
    return Survey(
      id: map['id'],
      title: map['title'],
      questionIDs: List<String>.from(map['questionIDs']),
      isActive: map['isActive'],
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }
}

class SurveyAssignment {
  final String id;
  final String surveyId;
  final String userId;
  final DateTime assignedAt;
  final String status;
  final DateTime? dueDate;

  SurveyAssignment({
    required this.id,
    required this.surveyId,
    required this.userId,
    required this.assignedAt,
    required this.status,
    this.dueDate,
  });

  factory SurveyAssignment.fromMap(Map<String, dynamic> map) {
    return SurveyAssignment(
      id: map['id'],
      surveyId: map['surveyId'],
      userId: map['userId'],
      assignedAt: _parseDate(map['assignedAt']),
      status: map['status'],
      dueDate: map['dueDate'] != null ? _parseDate(map['dueDate']) : null,
    );
  }
}

class Question {
  final String id;
  final String text;
  final String type;
  final List<String>? options;

  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options,
  });

  factory Question.fromMap(Map<String, dynamic> map) {
    return Question(
      id: map['id'],
      text: map['text'],
      type: map['type'],
      options: map['options'] != null ? List<String>.from(map['options']) : null,
    );
  }
}