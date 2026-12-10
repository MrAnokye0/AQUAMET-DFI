import { onDocumentCreated } from "firebase-functions/v2/firestore";
import { logger } from "firebase-functions";

/**
 * 2nd-generation Cloud Functions for the shared Aquamet DFI Firebase project.
 *
 * Planned functions (from docs/DFI product overview.docx):
 *  - catch record verification and offline sync reconciliation
 *  - SOS alert fan-out (FCM + SMS fallback) and trip check-in timeouts
 *  - announcements / market price publishing
 *  - scheduled dashboard aggregations and CSV exports
 */

export const onCatchCreated = onDocumentCreated(
  "catches/{catchId}",
  async (event) => {
    logger.info("New catch record created", {
      catchId: event.params.catchId,
    });
  },
);
