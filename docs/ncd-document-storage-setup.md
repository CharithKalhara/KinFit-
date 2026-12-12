# KinFit NCD document storage

KinFit uses Firebase Authentication and Firestore for accounts and NCD approval
status. Approval letters and prescriptions are uploaded to a private Supabase
Storage bucket. The client sends its Firebase ID token to Supabase; no Supabase
secret/service-role key belongs in the app.

## Set up Supabase

1. Create a Supabase project and note its **Project URL** and **Publishable key**
   from the Connect panel. Do not use a `service_role` or secret key in KinFit.
2. In **Authentication → Sign In / Third-party Auth**, add **Firebase** and set
   the Firebase project ID to `kinfit-c9066`. Supabase must trust this issuer
   before it can validate KinFit users' Firebase ID tokens.
3. In **SQL Editor**, run [`../supabase/ncd_storage_setup.sql`](../supabase/ncd_storage_setup.sql).
   This creates the private `kinfit-ncd` bucket (10 MiB per file) and an
   insert-only policy. The policy checks the Firebase token issuer/audience and
   restricts each user to their own approval-letter and prescription folders.
   It grants no client read, list, update, or delete access.
   The policy supports Firebase's default token role (`anon`) and
   `authenticated`, while validating the Firebase project claims in either
   case. This avoids putting an Admin SDK or service-role key in the app.
4. Give the app the Project URL and Publishable key at build time. The current
   Codemagic workflow already defines these two client-safe values in
   `codemagic.yaml`; no Codemagic variable group is needed. The publishable key
   is intended for client apps. Never put a Supabase secret/service-role key
   in the workflow or app.

   For local runs, pass the values explicitly:

   ```powershell
   flutter run `
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co `
     --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

   For a release build, pass the same two `--dart-define` values to `flutter
   build apk` or `flutter build ios`. For Codemagic, add `SUPABASE_URL` and
   `SUPABASE_PUBLISHABLE_KEY` as environment variables for the workflow; its
   iOS build embeds both values when they are present.

## Review NCD applications

1. In Firebase Console → Firestore, open `kinfitAccounts/{uid}`. Confirm
   `track: ncd` and `status: pending`.
2. In the same Firestore document, copy `documents.approvalLetter` and
   `documents.prescription`. They contain the private Supabase object paths.
3. In Supabase → Storage → `kinfit-ncd`, open the matching files and review
   them. Keep them private; do not create public or long-lived share links.
4. In Firebase Console, set the Firestore document's string field `status` to
   `approved` or `rejected`. The app grants the arthritis workout track only
   after it observes `approved`.

The app uploads new object names on each submission, so it never overwrites a
previous application document. If an application is rejected and resubmitted,
reviewers can remove the old files from the Supabase dashboard after review.
Only the latest paths referenced by Firestore are the active application.

## Local setup and free-tier limits

The app can still start without Supabase configuration, but NCD document
submission stays disabled until both build-time values are supplied. Supabase's
free allowance is subject to its current quotas and service terms. Keep medical
documents only as long as needed for the approval process.

References: [Firebase third-party auth setup](https://supabase.com/docs/guides/auth/third-party/firebase-auth),
[Supabase Storage access control](https://supabase.com/docs/guides/storage/security/access-control).
