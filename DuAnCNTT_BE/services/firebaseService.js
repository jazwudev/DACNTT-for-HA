const admin = require('firebase-admin');
const fs = require('fs');

const serviceAccount = require('../finalsoa-fae05-firebase-adminsdk-w7pyy-9bdbae8806.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  databaseURL: 'https://finalsoa-fae05-default-rtdb.asia-southeast1.firebasedatabase.app/',
  storageBucket: 'gs://finalsoa-fae05.appspot.com',
});

const db = admin.firestore();
const bucket = admin.storage().bucket();

module.exports = {
  db,
  bucket,
};
