# Firebase Database Setup for Admin-Side Architecture

## Database Structure

Your Firebase Firestore should have this structure:

```
superadmin (collection)
├── client@example.com (document - replace with actual client email)
│   ├── company_name: "Example Company"
│   ├── industry: "Technology"
│   ├── size: "50-100"
│   ├── phone: "+1234567890"
│   ├── address: "123 Main St, City, State"
│   ├── logo_url: "https://example.com/logo.png" (optional)
│   ├── created_at: timestamp
│   │
│   ├── users (subcollection)
│   │   ├── user1_id (document)
│   │   │   ├── email: "user1@example.com"
│   │   │   ├── name: "John Doe"
│   │   │   ├── phone: "+1234567890" (optional)
│   │   │   ├── is_active: true
│   │   │   └── created_at: timestamp
│   │   │
│   │   └── user2_id (document)
│   │       ├── email: "user2@example.com"
│   │       ├── name: "Jane Smith"
│   │       ├── phone: "+0987654321"
│   │       ├── is_active: true
│   │       └── created_at: timestamp
│   │
│   ├── questions (subcollection)
│   │   ├── question1_id (document)
│   │   │   ├── text: "What is your age group?"
│   │   │   ├── type: "multiple_choice"
│   │   │   ├── options: ["18-25", "26-35", "36-45", "46-55", "55+"]
│   │   │   └── created_at: timestamp
│   │   │
│   │   ├── question2_id (document)
│   │   │   ├── text: "How satisfied are you with our service?"
│   │   │   ├── type: "rating"
│   │   │   ├── options: null
│   │   │   └── created_at: timestamp
│   │   │
│   │   └── question3_id (document)
│   │       ├── text: "Any additional comments?"
│   │       ├── type: "text"
│   │       ├── options: null
│   │       └── created_at: timestamp
│   │
│   ├── surveys (subcollection)
│   │   └── survey1_id (document)
│   │       ├── title: "Customer Satisfaction Survey"
│   │       ├── description: "Help us improve our services"
│   │       ├── question_ids: ["question1_id", "question2_id", "question3_id"]
│   │       ├── is_active: true
│   │       └── created_at: timestamp
│   │
│   ├── survey_assignments (subcollection)
│   │   ├── assignment1_id (document)
│   │   │   ├── survey_id: "survey1_id"
│   │   │   ├── user_id: "user1_id"
│   │   │   ├── status: "active"
│   │   │   └── assigned_at: timestamp
│   │   │
│   │   └── assignment2_id (document)
│   │       ├── survey_id: "survey1_id"
│   │       ├── user_id: "user2_id"
│   │       ├── status: "active"
│   │       └── assigned_at: timestamp
│   │
│   └── survey_responses (subcollection)
│       └── response1_id (document)
│           ├── user_id: "user1_id"
│           ├── survey_id: "survey1_id"
│           ├── responses: {
│           │   "question1_id": "26-35",
│           │   "question2_id": 4,
│           │   "question3_id": "Great service!"
│           │   }
│           └── submitted_at: timestamp
```

## Setup Steps

1. **Create Firebase Authentication Users**
   - Go to Firebase Console > Authentication
   - Add users with email/password for each person who will use the app

2. **Create Firestore Database**
   - Go to Firebase Console > Firestore Database
   - Create the structure above manually or use the admin panel

3. **Update Client ID**
   - In `lib/app_config.dart`, replace `client@example.com` with your actual client identifier

4. **Security Rules**
   ```javascript
   rules_version = '2';
   service cloud.firestore {
     match /databases/{database}/documents {
       // Allow authenticated users to read their assigned surveys and submit responses
       match /superadmin/{clientId}/users/{userId} {
         allow read: if request.auth != null && request.auth.token.email == resource.data.email;
       }
       
       match /superadmin/{clientId}/surveys/{surveyId} {
         allow read: if request.auth != null;
       }
       
       match /superadmin/{clientId}/questions/{questionId} {
         allow read: if request.auth != null;
       }
       
       match /superadmin/{clientId}/survey_assignments/{assignmentId} {
         allow read: if request.auth != null;
       }
       
       match /superadmin/{clientId}/survey_responses/{responseId} {
         allow create: if request.auth != null;
       }
     }
   }
   ```

## Question Types Supported

1. **multiple_choice**: Radio button selection from options array
2. **text**: Free text input
3. **rating**: 1-5 star rating system
4. **yes_no**: Simple Yes/No selection

## Testing Data

You can create test data with these sample documents to verify the app works correctly.