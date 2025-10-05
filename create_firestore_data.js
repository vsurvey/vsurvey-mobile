// Run this in Firebase Console > Firestore > Rules tab > Playground
// Or use Firebase Admin SDK

const clientId = 'client@example.com'; // Change this to your client email

// 1. Create client document
db.collection('superadmin').doc(clientId).set({
  company_name: 'Example Company',
  industry: 'Technology',
  size: '50-100',
  phone: '+1234567890',
  address: '123 Main St, City, State',
  created_at: new Date()
});

// 2. Create test users
db.collection('superadmin').doc(clientId).collection('users').doc('user1').set({
  email: 'john@example.com',
  name: 'John Doe',
  phone: '+1234567890',
  is_active: true,
  created_at: new Date()
});

// 3. Create questions
db.collection('superadmin').doc(clientId).collection('questions').doc('q1').set({
  text: 'What is your age group?',
  type: 'multiple_choice',
  options: ['18-25', '26-35', '36-45', '46-55', '55+'],
  created_at: new Date()
});

db.collection('superadmin').doc(clientId).collection('questions').doc('q2').set({
  text: 'Rate our service (1-5)',
  type: 'rating',
  created_at: new Date()
});

// 4. Create survey
db.collection('superadmin').doc(clientId).collection('surveys').doc('survey1').set({
  title: 'Customer Survey',
  description: 'Help us improve',
  question_ids: ['q1', 'q2'],
  is_active: true,
  created_at: new Date()
});

// 5. Assign survey to user
db.collection('superadmin').doc(clientId).collection('survey_assignments').add({
  survey_id: 'survey1',
  user_id: 'user1',
  status: 'active',
  assigned_at: new Date()
});