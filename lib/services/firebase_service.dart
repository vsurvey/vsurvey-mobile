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

  // Find which client this user belongs to by using the 'created_by' email.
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
    final String? clientEmail = userData['created_by'];

    if (clientEmail == null || clientEmail.isEmpty) {
      print('Error: User document is missing the required created_by field.');
      return null;
    }

    // 2. Now, find the client that has this email. (This is an inefficient query)
    final superadminQuery = await _firestore.collection('superadmin').get();
    for (var superadminDoc in superadminQuery.docs) {
      final clientQuery = await _firestore
          .collection('superadmin')
          .doc(superadminDoc.id)
          .collection('clients')
          .where('email', isEqualTo: clientEmail) // Search clients by email
          .limit(1)
          .get();

      if (clientQuery.docs.isNotEmpty) {
        // Found the client, so we can return its full path.
        final clientDoc = clientQuery.docs.first;
        final path = '${superadminDoc.id}/clients/${clientDoc.id}';
        return path;
      }
    }
    
    print('Error: A client with the email "$clientEmail" (from created_by field) was not found.');
    return null;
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
  
  // Get assigned surveys for a user
  static Future<List<models.Survey>> getAssignedSurveys(String userId, String userEmail) async {
    final clientPath = await findUserClient(userEmail);
    if (clientPath == null) {
      throw Exception('User is not assigned to a client or client could not be found.');
    }
    
    final userQuery = await _firestore.collection('users').where('email', isEqualTo: userEmail).limit(1).get();
    if(userQuery.docs.isEmpty) {
       throw Exception('Could not re-verify user document in /users.');
    }
    final correctUserId = userQuery.docs.first.id;

    final assignmentsQuery = await _firestore
        .collection('superadmin')
        .doc(clientPath.split('/')[0])
        .collection('clients')
        .doc(clientPath.split('/')[2])
        .collection('survey_assignments')
        .where('user_id', isEqualTo: correctUserId)
        .where('is_active', isEqualTo: true)
        .get();

    List<models.Survey> surveys = [];
    for (var assignment in assignmentsQuery.docs) {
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
        surveys.add(models.Survey.fromMap(surveyData));
      }
    }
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
      
      final questionIds = List<String>.from(surveyData['question_ids'] ?? []);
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