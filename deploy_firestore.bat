@echo off
REM Firebase Deployment Script for Windows
REM This script deploys Firestore rules and indexes

echo ================================
echo Firebase Firestore Deployment
echo ================================
echo.

REM Check if Firebase CLI is installed
where firebase >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo X Firebase CLI is not installed!
    echo Please install it by running: npm install -g firebase-tools
    echo Then run: firebase login
    pause
    exit /b 1
)

echo [OK] Firebase CLI found
echo.

REM Check if user is logged in
echo Checking Firebase authentication...
firebase projects:list >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo X Not logged in to Firebase
    echo Please run: firebase login
    pause
    exit /b 1
)

echo [OK] Authenticated
echo.

REM Deploy Firestore rules and indexes
echo Deploying Firestore rules and indexes...
firebase deploy --only firestore

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ================================
    echo [OK] Deployment Successful!
    echo ================================
    echo.
    echo Next steps:
    echo 1. Wait for indexes to build ^(check Firebase Console ^> Firestore ^> Indexes^)
    echo 2. Test the application
    echo 3. If you have existing messages, run the migration script ^(see FIREBASE_FIX_GUIDE.md^)
    echo.
) else (
    echo.
    echo X Deployment failed!
    echo Please check the error messages above and try again.
    pause
    exit /b 1
)

pause
