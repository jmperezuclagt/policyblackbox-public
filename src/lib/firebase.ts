import { initializeApp } from "firebase/app";
import {
  getAuth,
  initializeAuth,
  indexedDBLocalPersistence,
  browserLocalPersistence,
} from "firebase/auth";
import {
  getFirestore,
  initializeFirestore,
  persistentLocalCache,
  persistentMultipleTabManager,
  type Firestore,
} from "firebase/firestore";
import { getStorage } from "firebase/storage";
import { Capacitor } from "@capacitor/core";

const firebaseConfig = {
  apiKey: "AIzaSyBcAwTtzu9m8hUpdKKDt8hN5vwMDjZgFY4",
  authDomain: "policy-blackbox.firebaseapp.com",
  projectId: "policy-blackbox",
  storageBucket: "policy-blackbox.firebasestorage.app",
  messagingSenderId: "377246411679",
  appId: "1:377246411679:web:c2f702b3e6acf47cb86baa",
  measurementId: "G-07BGSDQF1Q",
};

const app = initializeApp(firebaseConfig);

// On native (Capacitor WKWebView) initialize Auth WITHOUT the popup/redirect resolver.
// getAuth() installs browserPopupRedirectResolver, whose initialization loads a hidden
// iframe from the Firebase authDomain to probe web-storage support. That cross-origin
// iframe never loads inside capacitor://localhost, so the auth init promise hangs and the
// first signInWithCredential / signInWithEmailAndPassword never resolves. Native sign-in
// uses the @capacitor-firebase/authentication native sheets, so the resolver isn't needed.
// Web keeps getAuth() so the website's signInWithPopup continues to work.
export const auth = Capacitor.isNativePlatform()
  ? initializeAuth(app, {
      persistence: [indexedDBLocalPersistence, browserLocalPersistence],
    })
  : getAuth(app);

// Persistent (IndexedDB) Firestore cache — app relaunches render policies
// instantly from disk while the server refresh happens in the background.
let _db: Firestore;
try {
  _db = initializeFirestore(app, {
    // Multi-tab manager relies on Web Locks / BroadcastChannel, which are
    // unreliable in the iOS WKWebView and can stall Firestore at startup
    // (frozen screens). Native has a single WebView, so use single-tab
    // persistence there; the web keeps multi-tab for real browser tabs.
    localCache: persistentLocalCache(
      Capacitor.isNativePlatform() ? {} : { tabManager: persistentMultipleTabManager() },
    ),
    // Drop `undefined` fields instead of throwing — a single undefined value
    // (e.g. a child with no employer) would otherwise reject the whole write
    // and, with persistence on, leave the caller's await hanging forever.
    ignoreUndefinedProperties: true,
  });
} catch {
  _db = getFirestore(app);
}
export const db = _db;
export const storage = getStorage(app);
