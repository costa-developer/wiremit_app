import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/secure_image_store.dart';
import '../../domain/models.dart';
import '../dashboard/dashboard_providers.dart';

const identityDocumentName = 'document';
const identitySelfieName = 'selfie';

enum DocumentType {
  passport('Passport', 'Passport photo page', 'Fit the photo page inside the frame'),
  nationalId('National ID', 'National ID photo', 'Fit the front of your ID inside the frame'),
  licence('Licence', 'Licence photo', 'Fit the front of your licence inside the frame');

  const DocumentType(this.label, this.reviewTitle, this.instruction);

  final String label;
  final String reviewTitle;
  final String instruction;
}

class CapturedDocument {
  const CapturedDocument({
    required this.fileName,
    required this.sizeBytes,
    required this.isPdf,
  });

  final String fileName;
  final int sizeBytes;
  final bool isPdf;
}

class IdentityFlowState {
  const IdentityFlowState({
    this.documentType = DocumentType.passport,
    this.document,
    this.selfieCaptured = false,
    this.consent = false,
    this.submitting = false,
    this.submitFailed = false,
    this.revision = 0,
  });

  final DocumentType documentType;
  final CapturedDocument? document;
  final bool selfieCaptured;
  final bool consent;
  final bool submitting;
  final bool submitFailed;

  /// Goes up whenever a stored image changes, so previews reload.
  final int revision;

  bool get canSubmit =>
      document != null && selfieCaptured && consent && !submitting;

  IdentityFlowState copyWith({
    DocumentType? documentType,
    CapturedDocument? document,
    bool clearDocument = false,
    bool? selfieCaptured,
    bool? consent,
    bool? submitting,
    bool? submitFailed,
    int? revision,
  }) {
    return IdentityFlowState(
      documentType: documentType ?? this.documentType,
      document: clearDocument ? null : (document ?? this.document),
      selfieCaptured: selfieCaptured ?? this.selfieCaptured,
      consent: consent ?? this.consent,
      submitting: submitting ?? this.submitting,
      submitFailed: submitFailed ?? this.submitFailed,
      revision: revision ?? this.revision,
    );
  }
}

class IdentityFlowNotifier extends Notifier<IdentityFlowState> {
  SecureImageStore get _store => ref.read(secureImageStoreProvider);

  @override
  IdentityFlowState build() {
    // Abandoning the flow (leaving every identity screen) deletes the images.
    final store = ref.read(secureImageStoreProvider);
    ref.onDispose(() => unawaited(store.deleteAll()));
    return const IdentityFlowState();
  }

  Future<void> setDocumentType(DocumentType type) async {
    if (type == state.documentType) return;
    // A photo of one document type is not valid for another.
    await clearDocument();
    if (!ref.mounted) return;
    state = state.copyWith(documentType: type);
  }

  Future<void> saveDocument(
    Uint8List bytes, {
    required String fileName,
    required bool isPdf,
  }) async {
    await _store.save(identityDocumentName, bytes);
    if (!ref.mounted) return;
    state = state.copyWith(
      document: CapturedDocument(
        fileName: fileName,
        sizeBytes: bytes.length,
        isPdf: isPdf,
      ),
      revision: state.revision + 1,
    );
  }

  Future<void> clearDocument() async {
    await _store.delete(identityDocumentName);
    if (!ref.mounted) return;
    state = state.copyWith(clearDocument: true, revision: state.revision + 1);
  }

  Future<void> saveSelfie(Uint8List bytes) async {
    await _store.save(identitySelfieName, bytes);
    if (!ref.mounted) return;
    state = state.copyWith(
      selfieCaptured: true,
      revision: state.revision + 1,
    );
  }

  Future<void> clearSelfie() async {
    await _store.delete(identitySelfieName);
    if (!ref.mounted) return;
    state = state.copyWith(
      selfieCaptured: false,
      revision: state.revision + 1,
    );
  }

  void setConsent(bool value) => state = state.copyWith(consent: value);

  /// Sends the check for review, then deletes the stored images.
  Future<bool> submit() async {
    if (!state.canSubmit) return false;
    state = state.copyWith(submitting: true, submitFailed: false);
    try {
      await ref
          .read(dashboardProvider.notifier)
          .setIdentityStatus(IdentityStatus.inReview);
      await _store.deleteAll();
      return true;
    } on Exception {
      if (ref.mounted) {
        state = state.copyWith(submitting: false, submitFailed: true);
      }
      return false;
    }
  }
}

/// Auto-disposes: closing the flow always clears the images.
final identityFlowProvider =
    NotifierProvider.autoDispose<IdentityFlowNotifier, IdentityFlowState>(
  IdentityFlowNotifier.new,
);

/// Decrypts a stored image for a preview. Reloads when [revision] changes.
final identityImageProvider = FutureProvider.autoDispose
    .family<Uint8List?, ({String name, int revision})>(
  (ref, key) => ref.read(secureImageStoreProvider).read(key.name),
);
