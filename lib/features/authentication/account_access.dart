import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum AccountState { chooseTrack, general, draft, pending, approved, rejected }

final accountAccess = AccountAccess();

class AccountAccess extends ChangeNotifier {
  AccountAccess() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      _watchAccount,
      onError: (Object _) {
        failed = true;
        notifyListeners();
      },
    );
  }

  late final StreamSubscription<User?> _authSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _profileSubscription;
  User? user;
  AccountState? state;
  bool authReady = false;
  bool failed = false;
  int _watchVersion = 0;

  bool get canUseWorkouts =>
      !failed &&
      (state == AccountState.general || state == AccountState.approved);

  DocumentReference<Map<String, dynamic>> profile(String uid) =>
      FirebaseFirestore.instance.collection('kinfitAccounts').doc(uid);

  void refresh() => _watchAccount(FirebaseAuth.instance.currentUser);

  void _watchAccount(User? nextUser) {
    final version = ++_watchVersion;
    unawaited(_profileSubscription?.cancel());
    user = nextUser;
    authReady = true;
    state = null;
    failed = false;
    if (nextUser != null) {
      _profileSubscription = profile(nextUser.uid)
          .snapshots(includeMetadataChanges: true)
          .listen(
            (snapshot) {
              if (version != _watchVersion ||
                  snapshot.metadata.hasPendingWrites) {
                return;
              }
              if (snapshot.metadata.isFromCache) {
                if (state != null) {
                  state = null;
                  notifyListeners();
                }
                return;
              }
              final data = snapshot.data();
              state = switch ((data?['track'], data?['status'])) {
                _ when !snapshot.exists => AccountState.chooseTrack,
                ('general', 'active') => AccountState.general,
                ('ncd', 'draft') => AccountState.draft,
                ('ncd', 'pending') => AccountState.pending,
                ('ncd', 'approved') => AccountState.approved,
                ('ncd', 'rejected') => AccountState.rejected,
                _ => null,
              };
              failed = state == null;
              notifyListeners();
            },
            onError: (Object _) {
              if (version != _watchVersion) return;
              state = null;
              failed = true;
              notifyListeners();
            },
          );
    }
    notifyListeners();
  }

  Future<void> chooseTrack(User owner, {required bool ncd}) =>
      profile(owner.uid).set({
        'track': ncd ? 'ncd' : 'general',
        'status': ncd ? 'draft' : 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

  @override
  void dispose() {
    unawaited(_authSubscription.cancel());
    unawaited(_profileSubscription?.cancel());
    super.dispose();
  }
}
