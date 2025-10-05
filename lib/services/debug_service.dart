import 'package:cloud_firestore/cloud_firestore.dart';

class DebugService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> debugUserPath(String userEmail) async {
    print('🔍 Searching for user: $userEmail');
    
    // Check if user exists in root users collection
    final rootUsers = await _firestore
        .collection('users')
        .where('email', isEqualTo: userEmail)
        .get();
    
    print('📁 Root users collection: ${rootUsers.docs.length} matches');
    if (rootUsers.docs.isNotEmpty) {
      print('👤 User data: ${rootUsers.docs.first.data()}');
    }

    // Check superadmin structure
    final superadminDocs = await _firestore.collection('superadmin').get();
    print('🏢 Superadmin docs: ${superadminDocs.docs.length}');
    
    for (var superDoc in superadminDocs.docs) {
      print('📋 Superadmin ID: ${superDoc.id}');
      
      final clientsDocs = await _firestore
          .collection('superadmin')
          .doc(superDoc.id)
          .collection('clients')
          .get();
      
      print('🏪 Clients in ${superDoc.id}: ${clientsDocs.docs.length}');
      
      for (var clientDoc in clientsDocs.docs) {
        print('🏢 Client ID: ${clientDoc.id}');
        
        // Check users in this client
        final usersDocs = await _firestore
            .collection('superadmin')
            .doc(superDoc.id)
            .collection('clients')
            .doc(clientDoc.id)
            .collection('users')
            .get();
        
        print('👥 Users in client ${clientDoc.id}: ${usersDocs.docs.length}');
        
        // Check survey assignments
        final assignmentsDocs = await _firestore
            .collection('superadmin')
            .doc(superDoc.id)
            .collection('clients')
            .doc(clientDoc.id)
            .collection('survey_assignments')
            .get();
        
        print('📝 Survey assignments in client ${clientDoc.id}: ${assignmentsDocs.docs.length}');
        
        for (var assignment in assignmentsDocs.docs) {
          print('📋 Assignment: ${assignment.data()}');
        }
      }
    }
  }
}