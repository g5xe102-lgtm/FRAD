const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
initializeApp();
const db = getFirestore();

function uidOf(request) {
  if (!request.auth) throw new HttpsError('unauthenticated', 'سجّل الدخول أولاً.');
  return request.auth.uid;
}

exports.claimDailyBonus = onCall(async (request) => {
  const uid = uidOf(request);
  const ref = db.collection('users').doc(uid);
  // Use Iraq local calendar date so the daily reward resets at midnight in Baghdad.\n  const today = new Intl.DateTimeFormat('en-CA', {\n    timeZone: 'Asia/Baghdad', year: 'numeric', month: '2-digit', day: '2-digit'\n  }).format(new Date());
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const data = snap.exists ? snap.data() : {};
    if (data.lastDailyClaim === today) throw new HttpsError('already-exists', 'استلمت مكافأة اليوم بالفعل.');
    tx.set(ref, {
      email: request.auth.token.email || null,
      points: (Number(data.points) || 0) + 300,
      lastDailyClaim: today,
      updatedAt: FieldValue.serverTimestamp()
    }, { merge: true });
    const log = db.collection('pointTransactions').doc();
    tx.create(log, { uid, amount: 300, type: 'daily_bonus', createdAt: FieldValue.serverTimestamp() });
    return { awarded: 300 };
  });
});

exports.createRedemption = onCall(async (request) => {
  const uid = uidOf(request);
  const points = Number(request.data?.points);
  const phone = String(request.data?.phone || '').trim();
  if (![10000, 20000].includes(points)) throw new HttpsError('invalid-argument', 'قيمة النقاط غير صحيحة.');
  if (!/^\+?[0-9]{10,15}$/.test(phone)) throw new HttpsError('invalid-argument', 'رقم الهاتف غير صحيح.');
  const userRef = db.collection('users').doc(uid);
  const orderRef = db.collection('redemptions').doc();
  const logRef = db.collection('pointTransactions').doc();
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(userRef);
    if (!snap.exists) throw new HttpsError('failed-precondition', 'ملف المستخدم غير موجود.');
    const balance = Number(snap.data().points) || 0;
    if (balance < points) throw new HttpsError('failed-precondition', 'رصيدك غير كافٍ.');
    tx.update(userRef, { points: balance - points, updatedAt: FieldValue.serverTimestamp() });
    tx.create(orderRef, {
      uid, points, phone, amountUsd: points === 10000 ? 5 : 10,
      carrier: null, status: 'pending', createdAt: FieldValue.serverTimestamp()
    });
    tx.create(logRef, {
      uid, amount: -points, type: 'redemption', redemptionId: orderRef.id,
      createdAt: FieldValue.serverTimestamp()
    });
  });
  return { requestId: orderRef.id };
});

exports.adminUpdateRedemption = onCall(async (request) => {
  uidOf(request);
  if (request.auth.token.admin !== true) throw new HttpsError('permission-denied', 'للمدير فقط.');
  const id = String(request.data?.requestId || '');
  const status = String(request.data?.status || '');
  const carrier = String(request.data?.carrier || '');
  if (!id || !['approved', 'fulfilled', 'rejected'].includes(status)) {
    throw new HttpsError('invalid-argument', 'بيانات الطلب غير صحيحة.');
  }
  if (carrier && !['زين العراق', 'آسياسيل', 'كورك'].includes(carrier)) {
    throw new HttpsError('invalid-argument', 'شركة غير صحيحة.');
  }
  const ref = db.collection('redemptions').doc(id);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists) throw new HttpsError('not-found', 'الطلب غير موجود.');
    const data = snap.data();
    if (['fulfilled', 'rejected'].includes(data.status)) throw new HttpsError('failed-precondition', 'الطلب مغلق.');
    let userRef = null;
    let userSnap = null;
    if (status === 'rejected') {
      userRef = db.collection('users').doc(data.uid);
      userSnap = await tx.get(userRef);
    }
    tx.update(ref, { status, carrier: carrier || data.carrier || null, reviewedAt: FieldValue.serverTimestamp() });
    if (status === 'rejected' && userSnap && userSnap.exists) {
      tx.update(userRef, { points: (Number(userSnap.data().points) || 0) + data.points });
      const refund = db.collection('pointTransactions').doc();
      tx.create(refund, { uid: data.uid, amount: data.points, type: 'redemption_refund', redemptionId: id, createdAt: FieldValue.serverTimestamp() });
    }
  });
  return { success: true };
});
