import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/survey_model.dart';

class SurveyService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<SurveyAssignment>> getUserAssignments(String clientId, String userId) async {
    final snapshot = await _firestore
        .collection('clients')
        .doc(clientId)
        .collection('survey_assignments')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .get();

    return snapshot.docs.map((doc) => SurveyAssignment.fromMap(doc.data())).toList();
  }

  Future<Survey> getSurvey(String surveyId) async {
    final doc = await _firestore.collection('surveys').doc(surveyId).get();
    return Survey.fromMap(doc.data()!);
  }

  Future<List<Question>> getQuestions(List<String> questionIds) async {
    final questions = <Question>[];
    for (String id in questionIds) {
      final doc = await _firestore.collection('questions').doc(id).get();
      questions.add(Question.fromMap(doc.data()!));
    }
    return questions;
  }

  Future<void> submitResponse(String clientId, String assignmentId, Map<String, dynamic> responses) async {
    await _firestore
        .collection('clients')
        .doc(clientId)
        .collection('survey_assignments')
        .doc(assignmentId)
        .collection('responses')
        .add({
      'responses': responses,
      'submittedAt': FieldValue.serverTimestamp(),
    });

    await _firestore
        .collection('clients')
        .doc(clientId)
        .collection('survey_assignments')
        .doc(assignmentId)
        .update({'status': 'completed'});
  }
}
