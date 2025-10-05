import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_models.dart' as models;

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Authentication
  static Future<User?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Get user data and find which client they belong to
  static Future<models.User?> getUserData(String userEmail, String clientId) async {
    // First check if user exists in root collection
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: userEmail)
        .limit(1)
        .get();
    
    if (userQuery.docs.isNotEmpty) {
      final userData = userQuery.docs.first.data();
      userData['id'] = userData['id'] ?? userQuery.docs.first.id;
      userData['name'] = userData['full_name'] ?? userData['name'];
      
      // Store the client_id if it exists in user data
      if (userData['client_id'] != null) {
        userData['client_id'] = userData['client_id'];
      }
      
      return models.User.fromMap(userData);
    }
    return null;
  }

  // Find which client this user belongs to
  static Future<String?> findUserClient(String userEmail) async {
    // Search through superadmin collection to find the client
    final superadminQuery = await _firestore.collection('superadmin').get();
    
    for (var superadminDoc in superadminQuery.docs) {
      final clientsQuery = await _firestore
          .collection('superadmin')
          .doc(superadminDoc.id)
          .collection('clients')
          .get();
      
      for (var clientDoc in clientsQuery.docs) {
        final usersQuery = await _firestore
            .collection('superadmin')
            .doc(superadminDoc.id)
            .collection('clients')
            .doc(clientDoc.id)
            .collection('users')
            .where('email', isEqualTo: userEmail)
            .limit(1)
            .get();
        
        if (usersQuery.docs.isNotEmpty) {
          return '${superadminDoc.id}/clients/${clientDoc.id}';
        }
      }
    }
    return null;
  }

  // Get client profile data
  static Future<models.ClientProfile?> getClientProfile(String clientId) async {
    final doc = await _firestore
        .collection('superadmin')
        .doc(clientId)
        .get();
    
    if (doc.exists) {
      final data = doc.data()!;
      data['id'] = doc.id;
      return models.ClientProfile.fromMap(data);
    }
    return null;
  }

  // Get assigned surveys for a user
  static Future<List<models.Survey>> getAssignedSurveys(String userId, String userEmail) async {
    // First find which client this user belongs to
    final clientPath = await findUserClient(userEmail);
    if (clientPath == null) {
      throw Exception('User is not assigned to any client');
    }

    // Get active survey assignments from the user's client
    final assignmentsQuery = await _firestore
        .collection('superadmin')
        .doc(clientPath.split('/')[0])
        .collection('clients')
        .doc(clientPath.split('/')[2])
        .collection('survey_assignments')
        .where('user_id', isEqualTo: userId)
        .where('status', isEqualTo: 'active')
        .get();

    List<models.Survey> surveys = [];
    
    for (var assignment in assignmentsQuery.docs) {
      final surveyId = assignment.data()['survey_id'];
      
      // Get survey details from the same client
      final surveyDoc = await _firestore
          .collection('superadmin')
          .doc(clientPath.split('/')[0])
          .collection('clients')
          .doc(clientPath.split('/')[2])
          .collection('surveys')
          .doc(surveyId)
          .get();
      
      if (surveyDoc.exists) {
        final surveyData = surveyDoc.data()!;
        surveyData['id'] = surveyDoc.id;
        surveys.add(models.Survey.fromMap(surveyData));
      }
    }
    
    return surveys;
  }

  // Get questions for a survey
  static Future<List<models.Question>> getSurveyQuestions(String surveyId, String clientId) async {
    // Get survey to get question IDs
    final surveyDoc = await _firestore
        .collection('superadmin')
        .doc(clientId)
        .collection('surveys')
        .doc(surveyId)
        .get();
    
    if (!surveyDoc.exists) return [];
    
    final questionIds = List<String>.from(surveyDoc.data()!['question_ids'] ?? []);
    List<models.Question> questions = [];
    
    for (String questionId in questionIds) {
      final questionDoc = await _firestore
          .collection('superadmin')
          .doc(clientId)
          .collection('questions')
          .doc(questionId)
          .get();
      
      if (questionDoc.exists) {
        final questionData = questionDoc.data()!;
        questionData['id'] = questionDoc.id;
        questions.add(models.Question.fromMap(questionData));
      }
    }
    
    return questions;
  }

  // Submit survey response
  static Future<void> submitSurveyResponse({
    required String surveyId,
    required String userId,
    required String clientId,
    required Map<String, dynamic> responses,
  }) async {
    final responseData = {
      'user_id': userId,
      'survey_id': surveyId,
      'responses': responses,
      'submitted_at': FieldValue.serverTimestamp(),
    };

    await _firestore
        .collection('superadmin')
        .doc(clientId)
        .collection('survey_responses')
        .add(responseData);
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static User? get currentUser => _auth.currentUser;
}