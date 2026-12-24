import '../../../document_engine/services/custom_cover_document.dart';
import '../../../l10n/app_localizations.dart';

String coverErrorMessage(AppLocalizations l, CoverError error) =>
    switch (error) {
      CoverError.pageCount => l.designPageCount,
      CoverError.pageSize => l.designPageSize,
      CoverError.unreadable => l.designBadFile,
    };
