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
      createdAt: map['createdAt'].toDate(),
      updatedAt: map['updatedAt'].toDate(),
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
      assignedAt: map['assignedAt'].toDate(),
      status: map['status'],
      dueDate: map['dueDate']?.toDate(),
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