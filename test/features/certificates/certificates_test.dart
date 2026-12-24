import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/document_engine/services/certificate_document.dart';
import 'package:bewerbung_studio/features/certificates/models/certificate.dart';
import 'package:bewerbung_studio/features/certificates/providers/certificates_provider.dart';
import 'package:bewerbung_studio/features/certificates/services/certificate_files.dart';
import 'package:bewerbung_studio/features/certificates/widgets/certificate_dialog.dart';
import 'package:bewerbung_studio/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Certificate draft(String id) => Certificate(
  id: id,
  filename: 'scan.PNG',
  fileKey: '${CertificateFiles.newId()}.png',
  pendingBytes: Uint8List.fromList(id.codeUnits),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('Managed certificates', () {
    late StoragePaths paths;
    setUp(() async {
      paths = StoragePaths(
        await Directory.systemTemp.createTemp('certificate_test_'),
      );
      await paths.createDirectories();
    });
    tearDown(() async {
      await paths.rootDirectory.delete(recursive: true);
    });

    test('only saved active entries export in manual order, replacement survives discard', () async {
      final container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
      addTearDown(container.dispose);
      await container.read(certificatesProvider.future);
      final notifier = container.read(certificatesProvider.notifier);
      final files = container.read(certificateFilesProvider);
      final a = draft('a');
      expect(a.displayTitle, 'scan.PNG');
      notifier
        ..apply(a)
        ..apply(draft('b'))
        ..apply(draft('c'))
        ..toggleCertificate('b')
        ..reorderCertificates(2, 0);
      expect(
        container
            .read(certificatesProvider)
            .requireValue
            .activeSavedCertificates,
        isEmpty,
      );
      expect(paths.certificatesDirectory.listSync(), isEmpty);
      await notifier.save();
      final saved = container
          .read(certificatesProvider)
          .requireValue
          .activeSavedCertificates;
      expect(saved.map((e) => e.id), ['c', 'a']);
      expect(saved.last.pendingBytes, isNull);
      final loaded = await container
          .read(certificatesRepositoryProvider)
          .load();
      expect(loaded.map((e) => e.id), ['c', 'a', 'b']);
      expect(loaded.last.isActive, isFalse);
      notifier
        ..apply(draft('a'))
        ..deleteCertificate('c')
        ..discardChanges();
      expect(await files.read(saved.last), a.pendingBytes);
      expect(
        container.read(certificatesProvider).requireValue.hasUnsavedChanges,
        isFalse,
      );
      notifier
        ..apply(draft('a'))
        ..deleteCertificate('c');
      await notifier.save();
      await expectLater(
        files.read(saved.last),
        throwsA(isA<FileSystemException>()),
      );
      expect(paths.certificatesDirectory.listSync().length, 2);
    });
    test(
      'failed metadata commit rolls back new files and rejects traversal',
      () async {
        final files = CertificateFiles(paths);
        await expectLater(
          files.persist([draft('a')], (_) async => throw StateError('failed')),
          throwsStateError,
        );
        expect(paths.certificatesDirectory.listSync(), isEmpty);
        await expectLater(
          files.read(
            const Certificate(
              id: 'x',
              filename: 'f.pdf',
              fileKey: '../profile.json',
            ),
          ),
          throwsFormatException,
        );
      },
    );
  });
  test('image becomes one A4 page and invalid file types fail', () async {
    final png = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
    );
    final result = await CertificateDocument.prepare('scan.PNG', png);
    expect(result.pages, 1);
    expect(latin1.decode(result.bytes), contains('/MediaBox'));
    for (final ext in ['pdf', 'jpg', 'jpeg', 'gif']) {
      await expectLater(
        CertificateDocument.prepare('scan.$ext', png),
        throwsFormatException,
      );
    }
  });
  for (final lang in ['de', 'en']) {
    testWidgets('only file is required ($lang)', (tester) async {
      Widget app(Certificate? item) => MaterialApp(
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CertificateDialog(key: ValueKey(item), certificate: item),
        ),
      );
      await tester.pumpWidget(app(null));
      await tester.pumpAndSettle();
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
      await tester.pumpWidget(app(draft('a')));
      await tester.pumpAndSettle();
      expect(find.text('scan.PNG'), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNotNull,
      );
    });
  }
}
