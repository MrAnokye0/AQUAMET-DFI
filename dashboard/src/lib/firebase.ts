"use client";

import { getApp, getApps, initializeApp } from "firebase/app";
import { getAnalytics, isSupported, type Analytics } from "firebase/analytics";
import { getAuth } from "firebase/auth";
import { getFirestore } from "firebase/firestore";
import { getStorage } from "firebase/storage";

// Client configuration for the shared `aquamet-dfi` Firebase project.
// Firebase web config values are public by design, not secrets.
const firebaseConfig = {
  apiKey: "AIzaSyCdf-_oi4LSdgE2CMctMrLMkCTwDbPA1c4",
  authDomain: "aquamet-dfi.firebaseapp.com",
  projectId: "aquamet-dfi",
  storageBucket: "aquamet-dfi.firebasestorage.app",
  messagingSenderId: "746038435178",
  appId: "1:746038435178:web:10bbc490d591c3f5879913",
  measurementId: "G-JPQB2MHK3B",
};

// Reuse the app during hot reloads / server rendering.
export const firebaseApp = getApps().length ? getApp() : initializeApp(firebaseConfig);

export const auth = getAuth(firebaseApp);
export const db = getFirestore(firebaseApp);
export const storage = getStorage(firebaseApp);

/** Analytics is browser-only; call this from a client component. */
export async function getFirebaseAnalytics(): Promise<Analytics | null> {
  if (typeof window === "undefined") return null;
  if (!(await isSupported())) return null;
  return getAnalytics(firebaseApp);
}
