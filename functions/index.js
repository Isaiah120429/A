const functions = require('firebase-functions');
const fetch = require('node-fetch');

const ONESIGNAL_APP_ID = "6eed93c0-d444-4990-9c6d-cc151a557578";
const ONESIGNAL_API_KEY = "os_v2_app_n3wzhqguirezbhdnzqkruvlvpbh2a657n37eifmyghmabwwrrhpkxjxgrlnyroq2644qzw4x2b5yua4ev5ydfyc6zo4vaihmbj7mjyy";

exports.sendPush = functions.https.onCall(async (data, context) => {
  const payload = {
    app_id: ONESIGNAL_APP_ID,
    headings: { en: data.title },
    contents: { en: data.message },
    data: data.data || {},
  };
  if (data.toAll) {
    payload.included_segments = ['All'];
  } else if (data.userId) {
    const admin = require('firebase-admin');
    if (!admin.apps.length) admin.initializeApp();
    const doc = await admin.firestore().collection('users').doc(data.userId).get();
    const onesignalId = doc.data()?.onesignalId;
    if (!onesignalId) throw new Error('No OneSignal ID');
    payload.include_player_ids = [onesignalId];
  } else if (data.role) {
    payload.filters = [{ field: "tag", key: "role", relation: "=", value: data.role }];
  } else {
    throw new Error('Invalid target');
  }
  const response = await fetch('https://onesignal.com/api/v1/notifications', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', 'Authorization': `Basic ${ONESIGNAL_API_KEY}` },
    body: JSON.stringify(payload),
  });
  return response.json();
});
