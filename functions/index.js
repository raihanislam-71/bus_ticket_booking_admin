const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getFirestore, FieldValue } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

/**
 * Triggers whenever the Admin app creates a notice in `notifications/{noticeId}`.
 * Sends FCM push notifications to both Mobile (`all_users` topic + tokens)
 * and Web (saved `fcmToken` / `webFcmToken` / `fcmTokens` in `users`).
 */
exports.sendNoticePushNotification = onDocumentCreated(
  "notifications/{noticeId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;

    const data = snap.data();
    if (!data || data.isActive === false || data.pushRequested === false) return;

    const title = String(data.title || "Rai Bus Notice").trim();
    const body = String(data.message || "").trim();
    const type = String(data.type || "General");
    const noticeId = event.params.noticeId;

    const payloadBase = {
      notification: { title, body },
      data: {
        noticeId,
        type,
        title,
        body,
        click_action: "FLUTTER_NOTIFICATION_CLICK",
      },
      android: {
        priority: "high",
        notification: { channelId: "rai_bus_notices", sound: "default" },
      },
      apns: {
        payload: { aps: { sound: "default" } },
      },
      webpush: {
        headers: { Urgency: "high" },
        notification: {
          title,
          body,
          icon: "/icons/Icon-192.png",
        },
      },
    };

    const messaging = getMessaging();
    let sentCount = 0;

    try {
      await messaging.send({ topic: "all_users", ...payloadBase });
      sentCount += 1;
    } catch (err) {
      console.error("Topic send error:", err);
    }

    const db = getFirestore();
    const usersSnap = await db.collection("users").get();
    const tokenSet = new Set();
    for (const doc of usersSnap.docs) {
      const u = doc.data();
      if (typeof u.fcmToken === "string" && u.fcmToken) tokenSet.add(u.fcmToken);
      if (typeof u.webFcmToken === "string" && u.webFcmToken) {
        tokenSet.add(u.webFcmToken);
      }
      if (Array.isArray(u.fcmTokens)) {
        for (const t of u.fcmTokens) {
          if (typeof t === "string" && t) tokenSet.add(t);
        }
      }
    }

    const tokens = Array.from(tokenSet);
    for (let i = 0; i < tokens.length; i += 500) {
      const chunk = tokens.slice(i, i + 500);
      try {
        const res = await messaging.sendEachForMulticast({
          tokens: chunk,
          ...payloadBase,
        });
        sentCount += res.successCount;
      } catch (err) {
        console.error("Multicast send error:", err);
      }
    }

    await snap.ref.update({
      pushSent: true,
      pushRecipientCount: sentCount,
      pushSentAt: FieldValue.serverTimestamp(),
    });
  }
);
