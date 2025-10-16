import 'package:flutter_test/flutter_test.dart';
import 'package:survey_person_login_page/models/admin_models.dart';

void main() {
  group('Survey Model Tests', () {
    test('Survey.fromMap creates valid survey object', () {
      final surveyData = {
        'id': 'test-id',
        'name': 'Test Survey',
        'title': 'Test Title',
        'description': 'Test Description',
        'questions': ['q1', 'q2', 'q3'],
        'question_ids': ['q1', 'q2'],
        'is_active': true,
        'createdAt': '2024-01-01T00:00:00.000Z',
      };

      final survey = Survey.fromMap(surveyData);

      expect(survey.id, equals('test-id'));
      expect(survey.title, equals('Test Survey')); // Uses 'name' field
      expect(survey.description, equals('Test Description'));
      expect(survey.questionIds, equals(['q1', 'q2', 'q3'])); // Uses 'questions' field
      expect(survey.isActive, isTrue);
      expect(survey.createdAt, isA<DateTime>());
    });

    test('Survey.fromMap handles missing fields gracefully', () {
      final surveyData = <String, dynamic>{};

      final survey = Survey.fromMap(surveyData);

      expect(survey.id, equals(''));
      expect(survey.title, equals('Untitled Survey'));
      expect(survey.description, isNull);
      expect(survey.questionIds, isEmpty);
      expect(survey.isActive, isTrue);
      expect(survey.createdAt, isA<DateTime>());
    });
  });

  group('Question Model Tests', () {
    test('Question.fromMap creates valid question object', () {
      final questionData = {
        'id': 'q1',
        'text': 'What is your favorite color?',
        'question_text': 'Alternative text',
        'type': 'multiple_choice',
        'response_type': 'single_select',
        'options': [
          {'id': 'opt1', 'text': 'Red', 'order': 0},
          {'id': 'opt2', 'text': 'Blue', 'order': 1},
        ],
        'createdAt': '2024-01-01T00:00:00.000Z',
      };

      final question = Question.fromMap(questionData);

      expect(question.id, equals('q1'));
      expect(question.text, equals('What is your favorite color?'));
      expect(question.type, equals('single_select')); // Uses response_type
      expect(question.options, equals(['Red', 'Blue']));
      expect(question.createdAt, isA<DateTime>());
    });

    test('Question.fromMap handles string options', () {
      final questionData = {
        'id': 'q1',
        'text': 'Test question',
        'options': ['Option 1', 'Option 2'],
        'createdAt': '2024-01-01T00:00:00.000Z',
      };

      final question = Question.fromMap(questionData);

      expect(question.options, equals(['Option 1', 'Option 2']));
    });
  });

  group('User Model Tests', () {
    test('User.fromMap creates valid user object', () {
      final userData = {
        'id': 'user1',
        'email': 'test@example.com',
        'full_name': 'John Doe',
        'name': 'Alternative Name',
        'phone': '+1234567890',
        'is_active': true,
        'is_profile_complete': true,
        'created_at': '2024-01-01T00:00:00.000Z',
      };

      final user = User.fromMap(userData);

      expect(user.id, equals('user1'));
      expect(user.email, equals('test@example.com'));
      expect(user.name, equals('John Doe')); // Uses full_name
      expect(user.phone, equals('+1234567890'));
      expect(user.isActive, isTrue);
      expect(user.isProfileComplete, isTrue);
      expect(user.createdAt, isA<DateTime>());
    });
  });
}