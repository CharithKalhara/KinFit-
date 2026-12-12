# KinFit Firebase account and arthritis review setup

The app uses the `kinfit-c9066` Firebase project. Every user needs a Firebase
email/password account and a Firestore account profile. General fitness is
available after setup. An arthritis (NCD) account has access to its application
screen until an administrator approves it. The Firebase session identifies the
applicant so their files and status are tied to the correct account.

## Provision Firebase

1. In Firebase Console, enable **Authentication → Sign-in method → Email/Password**.
2. Create the **default Firestore database** in a location appropriate for your
   deployment and participant data. The Cloud Storage rules use that database.
3. Enable **Storage** and provision the default bucket. Cloud Storage for
   Firebase requires the Blaze billing plan. Check that the bucket name matches
   `storageBucket` for Android and iOS in `lib/firebase_options.dart`.
4. Compare the current project rules with `firestore.rules` and
   `storage.rules` and preserve any policy for other apps using the project.
   This repository's rules deny unlisted paths. Publish them in Firebase
   Console or deploy both from the repo:

   ```powershell
   firebase deploy --only firestore:rules,storage --project kinfit-c9066
   ```

5. If prompted, grant Cloud Storage Rules the Firebase service permission to
   read Firestore. Storage uses the account's track and status to enforce the
   upload window. Use authorized reviewer accounts with only the IAM access
   needed to view the private files and update application records.

## Review an application

1. In **Firestore Database → Data**, open `kinfitAccounts/{uid}` and confirm
   `track` is `ncd` and `status` is `pending`. Use **Authentication → Users**
   to match the UID to the account when needed.
2. In **Storage → Files**, go to `kinfit-ncd/{uid}/` and review both
   `approval-letter` and `prescription`. Each file retains its content type
   even though the storage object name has no extension. Verify both files
   belong to the applicant before granting access. Keep documents private and
   avoid sharing download links.
3. Edit the Firestore document's **string** field `status` to `approved` or
   `rejected`. Leave `track` and `createdAt` unchanged. Approved users can open
   the arthritis track. Rejected users can submit both documents again. To
   withdraw workout access, change `status` to `rejected` and review any later
   submission before restoring access.

Client accounts can read only their own status. They can submit files while
their application is a draft or rejected. The app sets `pending` after both
uploads complete. Console reviewers must confirm both files themselves because
the Firestore rule cannot inspect Storage objects.

The workout history and daily check-ins are stored locally under the signed-in
account's UID. Old device-wide entries remain on disk and are not shown to any
signed-in account because the app cannot determine who owns them.
