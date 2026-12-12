import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

import '../../core/widgets/kinfit_widgets.dart';
import 'account_access.dart';

class AccountAccessScreen extends StatefulWidget {
  const AccountAccessScreen({super.key});

  @override
  State<AccountAccessScreen> createState() => _AccountAccessScreenState();
}

class _AccountAccessScreenState extends State<AccountAccessScreen> {
  static const _maxBytes = 10 * 1024 * 1024;
  static const _types = {
    'pdf': 'application/pdf',
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
  };
  final _files = <String, PlatformFile>{};
  bool _busy = false;
  String? _error;

  Future<void> _run(Future<void> Function() work, String errorMessage) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
    } on Object {
      if (mounted) setState(() => _error = errorMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick(String document) => _run(() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: _types.keys.toList(),
    );
    if (file == null || !mounted) return;
    final size = await file.xFile.length();
    if (!mounted) return;
    if (size <= 0 ||
        size > _maxBytes ||
        !_types.containsKey(file.extension?.toLowerCase())) {
      setState(() => _error = 'Choose a PDF, JPEG, or PNG up to 10 MB.');
      return;
    }
    setState(() => _files[document] = file);
  }, 'The file could not be opened. Try choosing it again.');

  Future<void> _submit(User owner) => _run(
    () async {
      for (final document in ['approval-letter', 'prescription']) {
        final file = _files[document]!;
        final bytes = await file.xFile.readAsBytes();
        if (bytes.isEmpty || bytes.length > _maxBytes) {
          if (mounted) setState(() => _error = 'Choose documents up to 10 MB.');
          return;
        }
        if (FirebaseAuth.instance.currentUser?.uid != owner.uid) return;
        await FirebaseStorage.instance
            .ref('kinfit-ncd/${owner.uid}/$document')
            .putData(
              bytes,
              SettableMetadata(
                contentType: _types[file.extension!.toLowerCase()],
                cacheControl: 'private, no-store',
              ),
            );
      }
      if (FirebaseAuth.instance.currentUser?.uid != owner.uid) return;
      await accountAccess.profile(owner.uid).update({
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
      });
      if (mounted) setState(_files.clear);
    },
    'The documents could not be submitted. Check your connection and try again.',
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accountAccess,
    builder: (context, _) {
      final state = accountAccess.state;
      final owner = accountAccess.user;
      return AppPage(
        title: 'KinFit account',
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (accountAccess.failed) ...[
                const SectionTitle('Account unavailable'),
                const Text('KinFit could not verify your account status.'),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Try again',
                  onPressed: accountAccess.refresh,
                ),
              ] else if (state == AccountState.chooseTrack &&
                  owner != null) ...[
                const SectionTitle('Choose your account type'),
                const Text(
                  'The arthritis track requires an approval letter and prescription reviewed by a KinFit administrator.',
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'General fitness',
                  onPressed: _busy ? null : () => _choose(owner, ncd: false),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _busy ? null : () => _choose(owner, ncd: true),
                  child: const Text('Arthritis track (NCD)'),
                ),
              ] else if (state == AccountState.pending) ...[
                const SectionTitle('Pending review'),
                const Text(
                  'Both documents were submitted. You’ll get access to workouts once a KinFit administrator approves your account.',
                ),
              ] else if ((state == AccountState.draft ||
                      state == AccountState.rejected) &&
                  owner != null) ...[
                SectionTitle(
                  state == AccountState.rejected
                      ? 'Documents need resubmission'
                      : 'Apply for the arthritis track',
                ),
                const Text(
                  'Submit your healthcare professional’s approval letter and prescription. KinFit’s reviewers will use them to review your application.',
                ),
                const SizedBox(height: 10),
                const Text('PDF, JPEG, or PNG. Up to 10 MB per document.'),
                const SizedBox(height: 18),
                _document('approval-letter', 'Approval letter'),
                _document('prescription', 'Prescription'),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: _busy ? 'Please wait…' : 'Submit for review',
                  onPressed: _busy || _files.length != 2
                      ? null
                      : () => _submit(owner),
                ),
              ] else
                const Center(child: KinfitProgressIndicator()),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (owner != null) ...[
                const SizedBox(height: 16),
                KinfitTextButton(
                  label: 'Sign out',
                  onPressed: () async {
                    if (_busy) return;
                    await _run(
                      FirebaseAuth.instance.signOut,
                      'Could not sign out. Try again.',
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      );
    },
  );

  Future<void> _choose(User owner, {required bool ncd}) => _run(
    () => accountAccess.chooseTrack(owner, ncd: ncd),
    'Your account type could not be saved. Try again.',
  );

  Widget _document(String document, String label) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: const KinfitIcon(Icons.description_outlined),
    title: Text(label),
    subtitle: Text(_files[document]?.name ?? 'Choose file'),
    trailing: const KinfitIcon(Icons.attach_file),
    onTap: _busy ? null : () => _pick(document),
  );
}
