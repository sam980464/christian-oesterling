importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.0/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyCiEaRb8pDL6TB5FZ6qpeIxJOqO9JT8W00",
  authDomain: "musicmarket-3f259.firebaseapp.com",
  projectId: "musicmarket-3f259",
  storageBucket: "musicmarket-3f259.firebasestorage.app",
  messagingSenderId: "59042127872",
  appId: "1:59042127872:web:50eaff6b80f2b1924278e5",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  const { title, body } = payload.notification ?? {};
  self.registration.showNotification(title ?? "MusicSwap", {
    body: body ?? "",
    icon: "/icons/Icon-192.png",
  });
});
