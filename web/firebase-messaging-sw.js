importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js");
importScripts("https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js");

firebase.initializeApp({
  apiKey: "AIzaSyAfVbWWeKM7gO4Wb3hsHP12RXnsGjNJJq8",
  authDomain: "finalsoa-fae05.firebaseapp.com",
  projectId: "finalsoa-fae05",
  storageBucket: "finalsoa-fae05.appspot.com",
  messagingSenderId: "79853946102",
  appId: "1:79853946102:web:f7ce38cd4a766bca43d8d7",
  measurementId: "G-5QF5YT3B3R"
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log("[firebase-messaging-sw.js] Received background message ", payload);
  
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/firebase-logo.png"
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
