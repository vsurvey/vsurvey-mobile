# Manual Firebase Setup Guide

## Step 1: Firebase Console Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `vsurvey-b1ef3`

## Step 2: Add Web App (if not already done)

1. Click "Add app" → Web (</>) icon
2. App nickname: `Survey App Web`
3. Check "Also set up Firebase Hosting"
4. Click "Register app"
5. Copy the config object (you'll need the web app ID)

## Step 3: Enable Authentication

1. Go to Authentication → Sign-in method
2. Enable "Email/Password"
3. Click Save

## Step 4: Create Firestore Database

1. Go to Firestore Database
2. Click "Create database"
3. Choose "Start in production mode"
4. Select a location (closest to your users)

## Step 5: Set Security Rules

Go to Firestore → Rules and paste this:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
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

## Step 6: Create Test Data

Go to Firestore → Data and create this structure:

### Collection: `superadmin`
### Document: `test-client@company.com`

```json
{
  "company_name": "Test Company",
  "industry": "Technology", 
  "size": "10-50",
  "phone": "+1234567890",
  "address": "123 Test St",
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Subcollection: `users`
### Document: `user1`

```json
{
  "email": "test@example.com",
  "name": "Test User",
  "phone": "+1234567890",
  "is_active": true,
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Subcollection: `questions`
### Document: `q1`

```json
{
  "text": "What is your age group?",
  "type": "multiple_choice",
  "options": ["18-25", "26-35", "36-45", "46+"],
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Document: `q2`

```json
{
  "text": "Rate our service (1-5)",
  "type": "rating",
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Subcollection: `surveys`
### Document: `survey1`

```json
{
  "title": "Test Survey",
  "description": "A test survey",
  "question_ids": ["q1", "q2"],
  "is_active": true,
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Subcollection: `survey_assignments`
### Document: `assignment1`

```json
{
  "survey_id": "survey1",
  "user_id": "user1", 
  "status": "active",
  "assigned_at": "2024-01-01T00:00:00Z"
}
```

## Step 7: Create Test User in Authentication

1. Go to Authentication → Users
2. Click "Add user"
3. Email: `test@example.com`
4. Password: `password123`

## Step 8: Update App Config

In `lib/app_config.dart`, change:
```dart
static const String clientId = 'test-client@company.com';
```

## Step 9: Test the App

1. Run: `flutter run -d chrome`
2. Login with: `test@example.com` / `password123`
3. You should see the test survey assigned

## Troubleshooting

- If you get "empty screen", check browser console for errors
- Make sure Firestore rules allow read access
- Verify the clientId matches your Firestore document ID
- Check that the user email matches between Auth and Firestore