#!/bin/bash
# Firebase Deployment Script
# This script deploys Firestore rules and indexes

echo "================================"
echo "Firebase Firestore Deployment"
echo "================================"
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null
then
    echo "❌ Firebase CLI is not installed!"
    echo "Please install it by running: npm install -g firebase-tools"
    echo "Then run: firebase login"
    exit 1
fi

echo "✓ Firebase CLI found"
echo ""

# Check if user is logged in
echo "Checking Firebase authentication..."
firebase projects:list > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "❌ Not logged in to Firebase"
    echo "Please run: firebase login"
    exit 1
fi

echo "✓ Authenticated"
echo ""

# Deploy Firestore rules and indexes
echo "Deploying Firestore rules and indexes..."
firebase deploy --only firestore

if [ $? -eq 0 ]; then
    echo ""
    echo "================================"
    echo "✓ Deployment Successful!"
    echo "================================"
    echo ""
    echo "Next steps:"
    echo "1. Wait for indexes to build (check Firebase Console > Firestore > Indexes)"
    echo "2. Test the application"
    echo "3. If you have existing messages, run the migration script (see FIREBASE_FIX_GUIDE.md)"
    echo ""
else
    echo ""
    echo "❌ Deployment failed!"
    echo "Please check the error messages above and try again."
    exit 1
fi
