# Web dashboard (planned)

Admin and super-admin web dashboard for Aquamet DFI.

**Stack:** Next.js + TypeScript.

**Status:** Next.js app scaffolded (empty App Router starter), configured as a static export for Firebase Hosting. No product screens implemented yet.

Planned areas (from `docs/`): dashboard/KPIs, records and approvals, canoes and fishers, danger zones, announcements, SOS alerts, users and roles, system settings, CSV export.

## Local development

```bash
cd dashboard
npm install
npm run dev
```

## Firebase

`src/lib/firebase.ts` initializes the shared `aquamet-dfi` Firebase project and exports `auth`, `db` (Firestore) and `storage`. The dashboard uses **Firestore** as its database, Firebase Auth for admin sign-in, and Firebase Storage for files. Realtime Database is not used.

## Build for Firebase Hosting

```bash
npm run build   # produces ../dashboard/out for Firebase Hosting
```

Deploy from the repository root with `firebase deploy --only hosting`.
