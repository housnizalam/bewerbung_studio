import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/storage_providers.dart';
import '../../../document_engine/services/custom_cover_document.dart';
import '../../../document_engine/templates/template_registry.dart';
import '../models/document_design.dart';
import '../repositories/design_repository.dart';

final designRepositoryProvider = Provider(
  (ref) => DesignRepository(
    ref.watch(applicationStorageProvider),
    ref.watch(storagePathsProvider),
  ),
);
final designProvider = AsyncNotifierProvider<DesignNotifier, DesignState>(
  DesignNotifier.new,
);

// SECTION: Saved design and independent draft
class DesignNotifier extends AsyncNotifier<DesignState> {
  @override
  Future<DesignState> build() async {
    final saved = await ref.watch(designRepositoryProvider).load();
    TemplateRegistry.resolve(saved.templateId);
    return DesignState(saved, saved);
  }

  DocumentDesign get _draft => state.requireValue.draft;
  void _edit(DocumentDesign value) {
    final current = state.requireValue;
    if (!current.saving) state = AsyncData(DesignState(current.saved, value));
  }

  void select(String id) {
    final selected = TemplateRegistry.resolve(id);
    final previous = TemplateRegistry.resolve(_draft.templateId);
    _edit(
      _draft.copyWith(
        templateId: id,
        primary: _draft.primary == previous.defaultColor
            ? selected.defaultColor
            : _draft.primary,
      ),
    );
  }

  void color(int value, {DocumentColorRole role = DocumentColorRole.primary}) {
    if (!TemplateRegistry.palette(_draft.templateId).containsKey(role)) return;
    _edit(_draft.withColor(role, value));
  }

  void resetColor() => _edit(
    _draft.resetPalette(
      TemplateRegistry.resolve(_draft.templateId).defaultColor,
    ),
  );
  void mode(CoverMode value) => _edit(_draft.copyWith(mode: value));
  void discard() => _edit(state.requireValue.saved);
  void remove() => _edit(
    _draft.copyWith(
      remove: true,
      mode: _draft.mode == CoverMode.custom ? CoverMode.none : _draft.mode,
    ),
  );
  Future<void> importCover(String filename, Uint8List bytes) async {
    await CustomCoverDocument.prepare(filename, bytes);
    if (!ref.mounted) return;
    _edit(
      _draft.copyWith(
        cover: CustomCover(filename: filename, pending: bytes),
        mode: CoverMode.custom,
      ),
    );
  }

  Future<void> save() async {
    final current = state.requireValue;
    if (current.saving || !current.dirty) return;
    if (!current.valid) throw CoverError.unreadable;
    state = AsyncData(DesignState(current.saved, current.draft, saving: true));
    try {
      final repo = ref.read(designRepositoryProvider);
      if (current.draft.mode == CoverMode.custom) {
        await repo.prepare(current.draft.cover!);
      }
      final result = await repo.save(current.saved, current.draft);
      state = AsyncData(DesignState(result, result));
    } catch (_) {
      state = AsyncData(current);
      rethrow;
    }
  }
}
