# Firebase Firestore Fix Guide

## Issues Fixed

### 1. Permission Denied Error (Not Logged In)
**Problem**: Users couldn't see lawyers when not logged in because Firestore rules required authentication.

**Solution**: Updated [firestore.rules](firestore.rules) to allow public read access to `users` and `lawyers` collections.

### 2. Composite Index Errors
**Problem**: Queries with multiple `where` clauses and `orderBy` required composite indexes.

**Solution**: Created [firestore.indexes.json](firestore.indexes.json) with all required composite indexes.

### 3. Message Query Issues
**Problem**: The message query used `whereIn` with multiple fields which is not supported efficiently.

**Solution**: Modified [lib/services/message_service.dart](lib/services/message_service.dart) to use a `chatId` field for more efficient querying.

## Deployment Steps

### Step 1: Deploy Firestore Rules

1. Open Firebase Console: https://console.firebase.google.com
2. Select your project
3. Go to **Firestore Database** > **Rules**
4. Replace the content with the rules from `firestore.rules`
5. Click **Publish**

**OR** use Firebase CLI:
```bash
firebase deploy --only firestore:rules
```

### Step 2: Deploy Firestore Indexes

**Option A: Using Firebase CLI (Recommended)**
```bash
firebase deploy --only firestore:indexes
```

**Option B: Manual Creation**
1. Open Firebase Console
2. Go to **Firestore Database** > **Indexes**
3. Click **Add Index** for each required index:

#### Required Indexes:

**lawyers collection:**
- Fields: `isSuspended` (Ascending), `isAvailable` (Ascending)
- Fields: `specialization` (Ascending), `isSuspended` (Ascending), `isAvailable` (Ascending)

**appointments collection:**
- Fields: `userId` (Ascending), `createdAt` (Descending)
- Fields: `lawyerId` (Ascending), `createdAt` (Descending)

**messages collection:**
- Fields: `chatId` (Ascending), `timestamp` (Descending)
- Fields: `senderId` (Ascending), `timestamp` (Descending)

**notifications collection:**
- Fields: `userId` (Ascending), `timestamp` (Descending)
- Fields: `userId` (Ascending), `isRead` (Ascending)

### Step 3: Update Existing Messages (If Any)

If you have existing messages in Firestore, you need to add the `chatId` field:

```javascript
// Run this script in Firebase Console > Firestore > Add data migration script
const admin = require('firebase-admin');
const db = admin.firestore();

async function migrateMessages() {
  const messagesSnapshot = await db.collection('messages').get();
  const batch = db.batch();
  
  messagesSnapshot.docs.forEach(doc => {
    const data = doc.data();
    const chatId = [data.senderId, data.receiverId].sort();
    const chatKey = `${chatId[0]}_${chatId[1]}`;
    
    batch.update(doc.ref, { chatId: chatKey });
  });
  
  await batch.commit();
  console.log('Migration completed!');
}

migrateMessages();
```

### Step 4: Test the Application

1. **Test without login:**
   - Open the app without logging in
   - Navigate to Home page
   - Verify you can see available lawyers ✓

2. **Test with login:**
   - Log in to the app
   - Navigate to Lawyers section
   - Verify you can see lawyers and request appointments ✓
   - Navigate to Appointments section
   - Verify no index error appears ✓
   - Navigate to Messages section
   - Verify no index error appears ✓
   - Navigate to Notifications section
   - Verify no index error appears ✓

## Important Notes

### Security Considerations

The updated rules allow **public read access** to users and lawyers collections. This means:
- ✓ Anyone can browse lawyers (even without login)
- ✓ Users can only edit their own profile
- ✓ Appointments, messages, and notifications are private

If you want to restrict lawyer browsing to logged-in users only, change:
```javascript
// In firestore.rules, change:
allow read: if true;
// To:
allow read: if request.auth != null;
```

### Index Building Time

After deploying indexes, Firebase needs time to build them:
- Small databases: 1-5 minutes
- Large databases: Can take hours
- Status: Check Firebase Console > Firestore Database > Indexes

### Common Issues

**Issue**: Still seeing index errors after deployment
**Solution**: Wait for indexes to finish building (check status in Firebase Console)

**Issue**: "chatId field not found" error in messages
**Solution**: Run the message migration script above

**Issue**: Permission denied after deploying rules
**Solution**: Make sure you clicked "Publish" in Firebase Console

## Files Modified

1. ✓ [firestore.rules](firestore.rules) - Updated security rules
2. ✓ [firestore.indexes.json](firestore.indexes.json) - Created composite indexes
3. ✓ [lib/services/message_service.dart](lib/services/message_service.dart) - Fixed message queries

## Verification Commands

```bash
# Check if Firebase is configured
firebase projects:list

# Deploy rules and indexes together
firebase deploy --only firestore

# Check deployment status
firebase deploy:list
```

---

**Status**: All fixes applied ✓  
**Deployment Required**: Yes  
**Estimated Time**: 5-10 minutes (+ index building time)
