import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/admin_models.dart' as models;

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get current user
  static User? get currentUser => _auth.currentUser;
  
  // Sign out
  static Future<void> signOut() async {
    await _auth.signOut();
  }
  
  // Check if user exists and is active (only check is_active field)
  static Future<bool> isUserActiveInDB(String userEmail) async {
    try {
      print('FirebaseService: Checking is_active for auto-logout: $userEmail');
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();
      
      if (userQuery.docs.isEmpty) {
        print('FirebaseService: User not found for auto-logout check');
        return false;
      }
      
      final userData = userQuery.docs.first.data();
      final isActive = userData['is_active'];
      print('FirebaseService: is_active value: $isActive');
      return isActive == true;
    } catch (e) {
      print('FirebaseService: Error checking is_active: $e');
      return false;
    }
  }
  
  // Check user is_active before authentication
  static Future<Map<String, dynamic>> checkUserBeforeAuth(String userEmail) async {
    try {
      print('FirebaseService: Checking is_active for: $userEmail');
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();
      
      if (userQuery.docs.isEmpty) {
        print('FirebaseService: User not found in database');
        return {'exists': false, 'message': 'User not found in database'};
      }
      
      final userData = userQuery.docs.first.data();
      print('FirebaseService: User data found: $userData');
      
      final isActive = userData['is_active'];
      
      print('FirebaseService: IsActive: $isActive');
      
      // Check if active
      if (isActive != true) {
        print('FirebaseService: User is not active');
        return {'exists': true, 'valid': false, 'message': 'Account Inactive: Your account has been deactivated by the administrator. Please contact your owner to reactivate your account.'};
      }
      
      print('FirebaseService: User validation passed');
      return {'exists': true, 'valid': true, 'message': 'User is valid'};
    } catch (e) {
      print('FirebaseService: Error checking user: $e');
      return {'exists': false, 'message': 'Error checking user status'};
    }
  }
  static Future<Map<String, dynamic>?> getFullUserProfile(String userEmail) async {
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        return userQuery.docs.first.data();
      }
      return null;
    }
  // Authentication
  static Future<User?> signInWithEmail(String email, String password) async {
    try {
      print('Attempting to sign in with email: $email');
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('Firebase authentication successful for: ${credential.user?.email}');
      return credential.user;
    } catch (e) {
      print('Firebase authentication failed: ${e.toString()}');
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Find which client this user belongs to by using the 'client_id' and 'superadmin_id' from the user's document.
  static Future<String?> findUserClient(String userEmail) async {
    // 1. Find the user in the root /users collection.
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: userEmail)
        .limit(1)
        .get();

    if (userQuery.docs.isEmpty) {
      print('Error: No user found in root /users collection for email: $userEmail');
      return null;
    }

    final userData = userQuery.docs.first.data();
    final String? clientId = userData['client_id'];
    final String? superadminId = userData['superadmin_id'];

    if (clientId == null || clientId.isEmpty || superadminId == null || superadminId.isEmpty) {
      print('Error: User document is missing the required client_id or superadmin_id field.');
      return null;
    }
    // Directly construct the path
    final path = '$superadminId/clients/$clientId';
    print('Constructed client path: $path');
    return path;
  }

  // Check if user profile is complete
  static Future<bool> isUserProfileComplete(String userEmail) async {
    try {
      final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        final data = userQuery.docs.first.data();
        return data['is_profile_complete'] == true &&
               data['full_name'] != null &&
               data['phone'] != null &&
               data['gender'] != null &&
               data['city'] != null &&
               data['education'] != null;
      }
      return false;
    } catch (e) {
      print('Error checking profile completion: $e');
      return false;
    }
  }

  // Update user details in the root /users collection
  static Future<void> updateUserData(String userEmail, Map<String, dynamic> data) async {
    try {
        final userQuery = await _firestore
          .collection('users')
          .where('email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        final docId = userQuery.docs.first.id;
        await _firestore.collection('users').doc(docId).update(data);
      } else {
        throw Exception('User document not found in root collection to update.');
      }
    } catch (e) {
      throw Exception('Failed to update user data: ${e.toString()}');
    }
  }

  // Get user data from the root /users collection
  static Future<models.User?> getUserData(String userEmail) async {
    print('FirebaseService: Looking up user data for email: $userEmail');
    final userQuery = await _firestore
        .collection('users')
        .where('email', isEqualTo: userEmail)
        .limit(1)
        .get();

    print('FirebaseService: User query returned ${userQuery.docs.length} documents');
    if (userQuery.docs.isNotEmpty) {
      final userData = userQuery.docs.first.data();
      userData['id'] = userQuery.docs.first.id;
      userData['name'] = userData['full_name'] ?? userData['name'];
      print('FirebaseService: User data found: ${userData['name']} (${userData['email']})');
      return models.User.fromMap(userData);
    }
    print('FirebaseService: No user data found for email: $userEmail');
    return null;
  }
  
  // Get assigned surveys stream for real-time updates
  static Stream<List<models.Survey>> getAssignedSurveysStream(String userId, String userEmail) async* {
    final clientPath = await findUserClient(userEmail);
    if (clientPath == null) {
      throw Exception('User is not assigned to a client or client could not be found.');
    }
    
    final userQuery = await _firestore.collection('users').where('email', isEqualTo: userEmail).limit(1).get();
    if(userQuery.docs.isEmpty) {
       throw Exception('Could not re-verify user document in /users.');
    }
    final correctUserId = userQuery.docs.first.id;

    yield* _firestore
        .collection('superadmin')
        .doc(clientPath.split('/')[0])
        .collection('clients')
        .doc(clientPath.split('/')[2])
        .collection('survey_assignments')
        .where('user_id', isEqualTo: correctUserId)
        .where('is_active', isEqualTo: true)
        .snapshots()
        .asyncMap((assignmentsSnapshot) async {
      List<models.Survey> surveys = [];
      for (var assignment in assignmentsSnapshot.docs) {
        final surveyId = assignment.data()['survey_id'];
        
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
          try {
            final survey = models.Survey.fromMap(surveyData);
            surveys.add(survey);
          } catch (e) {
            print('Error parsing survey data: $e');
          }
        }
      }
      return surveys;
    });
  }

  // Get assigned surveys for a user
  static Future<List<models.Survey>> getAssignedSurveys(String userId, String userEmail) async {
    print('FirebaseService: Getting assigned surveys for user: $userEmail (ID: $userId)');
    
    final clientPath = await findUserClient(userEmail);
    if (clientPath == null) {
      print('FirebaseService: No client path found for user');
      throw Exception('User is not assigned to a client or client could not be found.');
    }
    print('FirebaseService: Client path found: $clientPath');
    
    final userQuery = await _firestore.collection('users').where('email', isEqualTo: userEmail).limit(1).get();
    if(userQuery.docs.isEmpty) {
       print('FirebaseService: Could not re-verify user document');
       throw Exception('Could not re-verify user document in /users.');
    }
    final correctUserId = userQuery.docs.first.id;
    print('FirebaseService: Correct user ID: $correctUserId');

    final assignmentsQuery = await _firestore
        .collection('superadmin')
        .doc(clientPath.split('/')[0])
        .collection('clients')
        .doc(clientPath.split('/')[2])
        .collection('survey_assignments')
        .where('user_id', isEqualTo: correctUserId)
        .where('is_active', isEqualTo: true)
        .get();

    print('FirebaseService: Found ${assignmentsQuery.docs.length} survey assignments');

    List<models.Survey> surveys = [];
    for (var assignment in assignmentsQuery.docs) {
      final surveyId = assignment.data()['survey_id'];
      print('FirebaseService: Processing survey assignment: $surveyId');
      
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
        print('FirebaseService: Survey data retrieved: $surveyData');
        try {
          final survey = models.Survey.fromMap(surveyData);
          surveys.add(survey);
          print('FirebaseService: Successfully added survey: ${survey.title}');
        } catch (e) {
          print('FirebaseService: Error parsing survey data: $e');
          print('FirebaseService: Survey data that failed: $surveyData');
        }
      } else {
        print('FirebaseService: Survey document not found: $surveyId');
      }
    }
    print('FirebaseService: Returning ${surveys.length} surveys');
    return surveys;
  }

  // Get questions for a survey
  static Future<List<models.Question>> getSurveyQuestions(String surveyId, String userEmail) async {
    try {
      final clientPath = await findUserClient(userEmail);
      if (clientPath == null) throw Exception("Could not find client path for questions");

      print('Getting survey questions for surveyId: $surveyId, clientPath: $clientPath');

      final surveyDoc = await _firestore
          .collection('superadmin')
          .doc(clientPath.split('/')[0])
          .collection('clients')
          .doc(clientPath.split('/')[2])
          .collection('surveys')
          .doc(surveyId)
          .get();
      
      if (!surveyDoc.exists) {
        print('Survey document not found');
        return [];
      }
      
      final surveyData = surveyDoc.data()!;
      print('Survey data: $surveyData');
      
      final questionIds = List<String>.from(surveyData['questions'] ?? surveyData['question_ids'] ?? []);
      print('Question IDs: $questionIds');
      
      List<models.Question> questions = [];
      
      for (String questionId in questionIds) {
        final questionDoc = await _firestore
            .collection('superadmin')
            .doc(clientPath.split('/')[0])
            .collection('clients')
            .doc(clientPath.split('/')[2])
            .collection('questions')
            .doc(questionId)
            .get();
        
        if (questionDoc.exists) {
          final questionData = questionDoc.data()!;
          questionData['id'] = questionDoc.id;
          print('Question data: $questionData');
          questions.add(models.Question.fromMap(questionData));
        } else {
          print('Question not found: $questionId');
        }
      }
      
      print('Total questions loaded: ${questions.length}');
      return questions;
    } catch (e) {
      print('Error in getSurveyQuestions: $e');
      throw e;
    }
  }

  // Submit survey response with location data
  static Future<void> submitSurveyResponse({
    required String surveyId,
    required String userId,
    required String userEmail,
    required Map<String, dynamic> answers,
    required String constitution,
    required String area,
    required int boothNumber,
    required GeoPoint geoCode,
  }) async {
    final clientPath = await findUserClient(userEmail);
    if (clientPath == null) throw Exception("Could not find client path for response submission");

    final responseData = {
      'answers': answers,
      'area': area,
      'boothNumber': boothNumber,
      'constitution': constitution,
      'geoCode': geoCode,
      'submittedAt': FieldValue.serverTimestamp(),
      'userId': userId,
    };

    // Store in surveys/{surveyId}/responses/{responseId}
    await _firestore
        .collection('superadmin')
        .doc(clientPath.split('/')[0])
        .collection('clients')
        .doc(clientPath.split('/')[2])
        .collection('surveys')
        .doc(surveyId)
        .collection('responses')
        .add(responseData);
  }

}