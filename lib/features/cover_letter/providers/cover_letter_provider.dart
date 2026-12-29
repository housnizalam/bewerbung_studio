import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../../personal_data/providers/personal_data_provider.dart';
import '../models/cover_letter.dart';
import '../repositories/cover_letter_repository.dart';

final coverLetterRepositoryProvider = Provider(
  (ref) => CoverLetterRepository(
    ref.watch(profileStorageProvider),
    ref.watch(applicationStorageProvider),
  ),
);

// SECTION: Saved and draft letter
final coverLetterProvider =
    AsyncNotifierProvider<CoverLetterNotifier, CoverLetterState>(
      CoverLetterNotifier.new,
    );

class CoverLetterNotifier extends AsyncNotifier<CoverLetterState> {
  @override
  Future<CoverLetterState> build() async {
    final saved = await ref.watch(coverLetterRepositoryProvider).loadText();
    return CoverLetterState(saved, saved);
  }

  void edit(String text) {
    final current = state.requireValue;
    if (!current.saving) {
      state = AsyncData(CoverLetterState(current.saved, text));
    }
  }

  void discard() => edit(state.requireValue.saved);
  Future<void> save() async {
    final current = state.requireValue;
    if (current.saving || !current.dirty) return;
    state = AsyncData(
      CoverLetterState(current.saved, current.draft, saving: true),
    );
    try {
      await ref.read(coverLetterRepositoryProvider).saveText(current.draft);
      state = AsyncData(CoverLetterState(current.draft, current.draft));
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}

// SECTION: Persistent signing identity
final signatureProvider =
    AsyncNotifierProvider<SignatureNotifier, LetterSignature>(
      SignatureNotifier.new,
    );

class SignatureNotifier extends AsyncNotifier<LetterSignature> {
  bool _saving = false;
  bool get isSaving => _saving;
  @override
  Future<LetterSignature> build() async {
    final saved = await ref
        .watch(coverLetterRepositoryProvider)
        .loadSignature();
    if (saved != null) return saved;
    final personal = await ref.watch(personalDataProvider.future);
    return LetterSignature(
      name: '${personal.firstName} ${personal.lastName}'.trim(),
    );
  }

  Future<void> save(LetterSignature value) async {
    if (_saving) throw StateError('Signature save in progress');
    _saving = true;
    try {
      final result = await ref
          .read(coverLetterRepositoryProvider)
          .saveSignature(state.requireValue, value);
      state = AsyncData(result);
    } finally {
      _saving = false;
    }
  }
}
