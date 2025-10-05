#!/bin/bash

echo "Setting up Firebase for Survey App..."

# Add pub cache to PATH if not already there
export PATH="$PATH:$HOME/.pub-cache/bin"

# Configure Firebase for the new project
echo "Configuring Firebase project..."
flutterfire configure --project=vsurvey-b1ef3

echo "Firebase setup complete!"
echo ""
echo "Next steps:"
echo "1. Go to Firebase Console (https://console.firebase.google.com/)"
echo "2. Select your project: vsurvey-b1ef3"
echo "3. Enable Authentication with Email/Password"
echo "4. Create Firestore Database"
echo "5. Add the test data structure from test_data.json"
echo "6. Update lib/app_config.dart with your actual client ID"
echo ""
echo "For detailed setup instructions, see FIREBASE_SETUP.md"