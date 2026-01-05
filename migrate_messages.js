/**
 * Message Migration Script
 * 
 * This script adds the chatId field to existing messages in Firestore.
 * Run this in Firebase Console > Firestore or using Firebase Admin SDK.
 * 
 * IMPORTANT: Only run this if you have existing messages without chatId field.
 */

// Option 1: Run in Node.js with Firebase Admin SDK
const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

async function migrateMessages() {
  console.log('Starting message migration...');
  
  try {
    const messagesSnapshot = await db.collection('messages').get();
    
    if (messagesSnapshot.empty) {
      console.log('No messages found to migrate.');
      return;
    }
    
    console.log(`Found ${messagesSnapshot.size} messages to migrate.`);
    
    // Process in batches of 500 (Firestore limit)
    const batchSize = 500;
    let processedCount = 0;
    let batch = db.batch();
    
    for (const doc of messagesSnapshot.docs) {
      const data = doc.data();
      
      // Check if chatId already exists
      if (data.chatId) {
        console.log(`Message ${doc.id} already has chatId, skipping...`);
        continue;
      }
      
      // Create chatId from senderId and receiverId
      const s = data.senderId || '';
      const r = data.receiverId || '';
      const arr = [s, r].sort();
      const chatKey = `${arr[0]}_${arr[1]}`;
      
      batch.update(doc.ref, { chatId: chatKey });
      processedCount++;
      
      // Commit batch when it reaches the limit
      if (processedCount % batchSize === 0) {
        await batch.commit();
        console.log(`Committed batch of ${batchSize} messages...`);
        batch = db.batch(); // Create new batch
      }
    }
    
    // Commit remaining messages
    if (processedCount % batchSize !== 0) {
      await batch.commit();
      console.log(`Committed final batch of ${processedCount % batchSize} messages...`);
    }
    
    console.log(`✓ Migration completed! Updated ${processedCount} messages.`);
  } catch (error) {
    console.error('❌ Migration failed:', error);
    throw error;
  }
}

// Run the migration
migrateMessages()
  .then(() => {
    console.log('Migration script finished successfully.');
    process.exit(0);
  })
  .catch((error) => {
    console.error('Migration script failed:', error);
    process.exit(1);
  });


// Option 2: Simple version for Firebase Console
// Copy and paste this in Firebase Console > Firestore > Run Query
/*
async function quickMigrate() {
  const snapshot = await firebase.firestore().collection('messages').get();
  
  const batch = firebase.firestore().batch();
  
  snapshot.docs.forEach(doc => {
    const data = doc.data();
    if (!data.chatId) {
      const chatId = [data.senderId, data.receiverId].sort();
      const chatKey = `${chatId[0]}_${chatId[1]}`;
      batch.update(doc.ref, { chatId: chatKey });
    }
  });
  
  await batch.commit();
  console.log('Migration completed!');
}

quickMigrate();
*/
