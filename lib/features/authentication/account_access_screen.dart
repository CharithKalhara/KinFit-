import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../app/theme.dart';
import '../../core/widgets/kinfit_widgets.dart';
import 'account_access.dart';
import 'ncd_document_storage.dart';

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
      if (!NcdDocumentStorage.isConfigured) {
        if (mounted) {
          setState(
            () => _error =
                'Document storage is not configured yet. Please try again later.',
          );
        }
        return;
      }
      final documentPaths = <String, String>{};
      for (final document in ['approval-letter', 'prescription']) {
        final file = _files[document]!;
        final bytes = await file.xFile.readAsBytes();
        if (bytes.isEmpty || bytes.length > _maxBytes) {
          if (mounted) setState(() => _error = 'Choose documents up to 10 MB.');
          return;
        }
        if (FirebaseAuth.instance.currentUser?.uid != owner.uid) return;
        documentPaths[document == 'approval-letter'
            ? 'approvalLetter'
            : 'prescription'] = await NcdDocumentStorage.upload(
          uid: owner.uid,
          documentType: document,
          extension: file.extension!.toLowerCase(),
          contentType: _types[file.extension!.toLowerCase()]!,
          bytes: bytes,
        );
      }
      if (FirebaseAuth.instance.currentUser?.uid != owner.uid) return;
      await accountAccess.profile(owner.uid).update({
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
        'documents': documentPaths,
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
        title: state == AccountState.pending
            ? 'Application status'
            : 'Account setup',
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
            children: [
              _header(state),
              const SizedBox(height: 22),
              if (accountAccess.failed) ...[
                _statusPanel(
                  icon: Icons.cloud_off_outlined,
                  title: 'Account unavailable',
                  body:
                      'KinFit could not verify your account status. Check your connection and try again.',
                ),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: 'Try again',
                  onPressed: accountAccess.refresh,
                ),
              ] else if (state == AccountState.chooseTrack &&
                  owner != null) ...[
                _sectionHeading(
                  'Choose your path',
                  'Select the experience that suits you.',
                ),
                const SizedBox(height: 14),
                _trackCard(
                  icon: Icons.fitness_center_rounded,
                  title: 'General fitness',
                  description:
                      'Movement coaching and workouts for everyday fitness.',
                  action: 'Continue',
                  onTap: _busy ? null : () => _choose(owner, ncd: false),
                  primary: true,
                ),
                const SizedBox(height: 12),
                _trackCard(
                  icon: Icons.accessibility_new_rounded,
                  title: 'Arthritis support (NCD)',
                  description:
                      'Gentle, adapted exercises after your documents are reviewed.',
                  action: 'Apply for access',
                  onTap: _busy ? null : () => _choose(owner, ncd: true),
                ),
              ] else if (state == AccountState.pending) ...[
                _statusPanel(
                  icon: Icons.hourglass_top_rounded,
                  title: 'Your application is in review',
                  body:
                      'Your approval letter and prescription have been submitted. Arthritis support exercises will unlock after a KinFit administrator reviews your application.',
                  badge: 'PENDING REVIEW',
                ),
                const SizedBox(height: 14),
                _nextStepCard(),
              ] else if ((state == AccountState.draft ||
                      state == AccountState.rejected) &&
                  owner != null) ...[
                _sectionHeading(
                  state == AccountState.rejected
                      ? 'Update your documents'
                      : 'Apply for arthritis support',
                  state == AccountState.rejected
                      ? 'Choose the updated documents below to submit your application again.'
                      : 'Add the documents your healthcare professional provided. A KinFit administrator will review them before enabling the adapted workouts.',
                ),
                const SizedBox(height: 18),
                _document(
                  'approval-letter',
                  'Approval letter',
                  'From your healthcare professional',
                ),
                const SizedBox(height: 10),
                _document(
                  'prescription',
                  'Prescription',
                  'Your current prescription',
                ),
                const SizedBox(height: 14),
                _uploadGuidance(),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: _busy ? 'Submitting documents…' : 'Submit for review',
                  onPressed: _busy || _files.length != 2
                      ? null
                      : () => _submit(owner),
                  icon: Icons.lock_outline_rounded,
                ),
              ] else
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: KinfitProgressIndicator()),
                ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                _messageCard(_error!, isError: true),
              ],
              if (owner != null) ...[
                const SizedBox(height: 22),
                Divider(color: KinfitColors.line),
                KinfitTextButton(
                  label: 'Sign out of KinFit',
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

  Widget _header(AccountState? state) {
    final isPending = state == AccountState.pending;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KinfitColors.green,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(15),
            ),
            child: KinfitIcon(
              isPending
                  ? Icons.verified_user_outlined
                  : Icons.favorite_outline_rounded,
              color: KinfitColors.lime,
              size: 23,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPending ? 'APPLICATION UPDATE' : 'A PERSONAL MOVEMENT PLAN',
                  style: const TextStyle(
                    color: KinfitColors.lime,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  isPending ? 'Thanks for applying.' : 'Let’s get you started.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  isPending
                      ? 'We’ll update your access after the review.'
                      : 'Choose the KinFit experience that fits your needs.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .84),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.headlineSmall),
      const SizedBox(height: 6),
      Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );

  Widget _trackCard({
    required IconData icon,
    required String title,
    required String description,
    required String action,
    required VoidCallback? onTap,
    bool primary = false,
  }) => Material(
    color: primary ? KinfitColors.softSurface : KinfitColors.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primary
                ? KinfitColors.green.withValues(alpha: .22)
                : KinfitColors.line,
          ),
        ),
        child: Row(
          children: [
            _iconTile(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    action,
                    style: TextStyle(
                      color: KinfitColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const KinfitIcon(
              Icons.arrow_forward_ios_rounded,
              color: KinfitColors.green,
              size: 16,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _statusPanel({
    required IconData icon,
    required String title,
    required String body,
    String? badge,
  }) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(21),
      border: Border.all(color: KinfitColors.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _iconTile(icon),
            const SizedBox(width: 13),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          body,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: KinfitColors.ink),
        ),
        if (badge != null) ...[
          const SizedBox(height: 17),
          InfoPill(icon: Icons.schedule_rounded, label: badge),
        ],
      ],
    ),
  );

  Widget _nextStepCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: KinfitColors.softSurface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KinfitIcon(Icons.info_outline_rounded, color: KinfitColors.green),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'You can sign out and return later. Your application status will update here after review.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: KinfitColors.ink),
          ),
        ),
      ],
    ),
  );

  Widget _uploadGuidance() => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: KinfitColors.alertSurface,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const KinfitIcon(
          Icons.lock_outline_rounded,
          color: KinfitColors.green,
          size: 19,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Documents are uploaded privately for review. PDF, JPEG, or PNG up to 10 MB each.',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: KinfitColors.ink),
          ),
        ),
      ],
    ),
  );

  Widget _document(String document, String label, String hint) {
    final file = _files[document];
    return Material(
      color: KinfitColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: _busy ? null : () => _pick(document),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            border: Border.all(
              color: file == null
                  ? KinfitColors.line
                  : KinfitColors.green.withValues(alpha: .45),
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              _iconTile(
                file == null
                    ? Icons.description_outlined
                    : Icons.task_alt_rounded,
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(
                      file?.name ?? hint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                file == null ? 'Choose' : 'Change',
                style: TextStyle(
                  color: KinfitColors.green,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconTile(IconData icon) => Container(
    width: 46,
    height: 46,
    decoration: BoxDecoration(
      color: KinfitColors.softSurface,
      borderRadius: BorderRadius.circular(14),
    ),
    child: KinfitIcon(icon, color: KinfitColors.green, size: 21),
  );

  Widget _messageCard(String message, {required bool isError}) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: isError ? KinfitColors.softOrange : KinfitColors.softSurface,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Text(
      message,
      style: TextStyle(
        color: isError
            ? Theme.of(context).colorScheme.error
            : KinfitColors.green,
      ),
    ),
  );
}
