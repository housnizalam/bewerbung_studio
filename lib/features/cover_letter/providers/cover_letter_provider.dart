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
    final repository = ref.watch(coverLetterRepositoryProvider);
    final [saved, company] = await Future.wait([
      repository.loadText(),
      repository.loadCompany(),
    ]);
    return CoverLetterState(
      saved,
      saved,
      savedCompany: company,
      draftCompany: company,
    );
  }

  void edit(String text) => _edit(text: text);
  void editCompany(String company) => _edit(company: company);

  void _edit({String? text, String? company}) {
    final current = state.requireValue;
    if (!current.saving) {
      state = AsyncData(
        CoverLetterState(
          current.saved,
          text ?? current.draft,
          savedCompany: current.savedCompany,
          draftCompany: company ?? current.draftCompany,
        ),
      );
    }
  }

  void discard() {
    final current = state.requireValue;
    _edit(text: current.saved, company: current.savedCompany);
  }

  Future<void> save() async {
    final current = state.requireValue;
    if (current.saving || !current.dirty) return;
    final company = current.draftCompany.trim();
    state = AsyncData(
      CoverLetterState(
        current.saved,
        current.draft,
        saving: true,
        savedCompany: current.savedCompany,
        draftCompany: current.draftCompany,
      ),
    );
    try {
      await ref
          .read(coverLetterRepositoryProvider)
          .saveLetter(current.draft, company);
      state = AsyncData(
        CoverLetterState(
          current.draft,
          current.draft,
          savedCompany: company,
          draftCompany: company,
        ),
      );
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
