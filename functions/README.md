# Firebase Cloud Functions (planned)

**Stack:** TypeScript, 2nd-generation Cloud Functions.

**Status:** TypeScript project scaffolded with one example 2nd-gen Firestore trigger. No production logic implemented yet.

Planned responsibilities (from `docs/`): offline catch sync, SOS alert delivery (with SMS fallback), trip check-in timeouts, record verification, announcements/market prices, and scheduled aggregation for the dashboard.

## Local development

```bash
cd functions
npm install
npm run build
npm run serve   # Firebase emulator
```

Deploy from the repository root against the shared Firebase project used by `mobile/` and `dashboard/`.
