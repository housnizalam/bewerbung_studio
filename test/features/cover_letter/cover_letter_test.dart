import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bewerbung_studio/core/providers/storage_providers.dart';
import 'package:bewerbung_studio/core/storage/storage_paths.dart';
import 'package:bewerbung_studio/features/cover_letter/models/cover_letter.dart';
import 'package:bewerbung_studio/features/cover_letter/providers/cover_letter_provider.dart';
import 'package:bewerbung_studio/features/cover_letter/services/signature_processor.dart';
import 'package:bewerbung_studio/features/personal_data/models/personal_data.dart';
import 'package:bewerbung_studio/features/personal_data/providers/personal_data_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

Uint8List sample() {
  final image = img.Image(width: 12, height: 10, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(247, 248, 249, 255));
  image.setPixelRgba(2, 2, 20, 30, 40, 120);
  image.setPixelRgba(9, 5, 0, 40, 210, 255);
  image.setPixelRgba(3, 3, 5, 5, 5, 0);
  return img.encodePng(image);
}

void main() {
  test(
    'Near-white paper removed, ink and transparency retained, repeatable crop',
    () {
      final input = sample();
      final png = SignatureProcessor.process(input, 235);
      final crop = img.decodePng(png)!;
      expect((crop.width, crop.height), (8, 4));
      expect(crop.getPixel(0, 0).a, 120);
      expect(crop.getPixel(7, 3).b, 210);
      expect(crop.getPixel(1, 1).a, 0);
      expect(crop.getPixel(1, 0).a, 0);
      expect(img.decodePng(SignatureProcessor.process(input, 255))!.width, 12);
      expect(SignatureProcessor.process(input, 235), png);
      expect(input, sample());
      final jpeg = img.encodeJpg(img.decodePng(input)!);
      expect(img.decodePng(SignatureProcessor.process(jpeg, 235)), isNotNull);
    },
  );
  test('Reject empty image and invalid bytes', () {
    final blank = img.encodePng(
      img.Image(width: 20, height: 20, numChannels: 4),
    );
    for (final input in [blank, Uint8List(20)]) {
      expect(
        () => SignatureProcessor.process(input, 230),
        throwsFormatException,
      );
    }
  });
  test('Gray paper, gradients and sharp shadows retain fine blue and black strokes', () {
    final scan = img.Image(width: 240, height: 120, numChannels: 4);
    for (final pixel in scan) {
      final paper =
          175 +
          pixel.x ~/ 4 +
          pixel.y ~/ 8 -
          (pixel.x >= 100 && pixel.x < 160 ? 58 : 0);
      pixel.setRgba(paper, paper, paper, 255);
    }
    for (int x = 20; x < 220; x++) {
      scan.setPixelRgba(x, 30, 7, 28, 155, 255);
      scan.setPixelRgba(x, 80, 20, 20, 20, 255);
    }
    final image = img.decodePng(
      SignatureProcessor.process(img.encodePng(scan), 235),
    )!;
    expect((image.width, image.height), (200, 51));
    for (final pixel in image) {
      if (pixel.y == 0) {
        expect([pixel.r, pixel.g, pixel.b, pixel.a], [7, 28, 155, 255]);
      } else if (pixel.y == 50) {
        expect([pixel.r, pixel.g, pixel.b, pixel.a], [20, 20, 20, 255]);
      } else {
        expect(pixel.a, 0);
      }
    }
  });
  test('Transparent PNG retains partial alpha and solid ink interiors', () {
    final source = img.Image(width: 80, height: 50, numChannels: 4);
    for (int y = 15; y < 35; y++) {
      for (int x = 10; x < 70; x++) {
        source.setPixelRgba(x, y, 10, 10, 10, y == 15 ? 78 : 255);
      }
    }
    final result = img.decodePng(
      SignatureProcessor.process(img.encodePng(source), 235),
    )!;
    expect((result.width, result.height), (60, 20));
    expect(result.getPixel(0, 0).a, 78);
    expect(result.getPixel(25, 10).a, 255);
  });
  test('Faint edges soften gradually and respond to threshold', () {
    final source = img.Image(width: 100, height: 30, numChannels: 4);
    img.fill(source, color: img.ColorRgba8(210, 210, 210, 255));
    for (int x = 15; x < 85; x++) {
      source.setPixelRgba(x, 9, 190, 190, 190, 255);
      source.setPixelRgba(x, 10, 28, 28, 28, 255);
    }
    final bytes = img.encodePng(source);
    final result = img.decodePng(SignatureProcessor.process(bytes, 235))!;
    expect(result.getPixel(1, 0).a, inExclusiveRange(0, 255));
    expect(img.decodePng(SignatureProcessor.process(bytes, 180))!.height, 1);
    expect(result.getPixel(1, 1).a, 255);
  });
  group('Persistence', () {
    late StoragePaths paths;
    late ProviderContainer container;
    setUp(() async {
      paths = StoragePaths(
        await Directory.systemTemp.createTemp('letter_test_'),
      );
      await paths.createDirectories();
      container = ProviderContainer(
        overrides: [storagePathsProvider.overrideWithValue(paths)],
      );
    });
    tearDown(() async {
      container.dispose();
      await paths.rootDirectory.delete(recursive: true);
    });
    test('Save, discard and restart preserve unrelated JSON fields and exclude drafts', () async {
      await paths.applicationFile.writeAsString(
        '{"schemaVersion":1,"another":42}',
      );
      await container.read(coverLetterProvider.future);
      final notifier = container.read(coverLetterProvider.notifier);
      notifier.edit('Sehr geehrte\n\nGrüße');
      expect(container.read(coverLetterProvider).requireValue.saved, isEmpty);
      await notifier.save();
      notifier
        ..edit('Draft')
        ..discard();
      expect(
        container.read(coverLetterProvider).requireValue.draft,
        'Sehr geehrte\n\nGrüße',
      );
      expect(
        jsonDecode(await paths.applicationFile.readAsString())['another'],
        42,
      );
      container.invalidate(coverLetterProvider);
      expect(
        (await container.read(coverLetterProvider.future)).saved,
        'Sehr geehrte\n\nGrüße',
      );
    });
    test('Profile write failure keeps the previous signature and removes pending files', () async {
      final repo = container.read(coverLetterRepositoryProvider);
      final original = sample();
      final value = LetterSignature(
        name: 'Signer',
        original: original,
        png: SignatureProcessor.process(original, 235),
      );
      final previous = await repo.saveSignature(
        const LetterSignature(name: ''),
        value,
      );
      final profile = await paths.profileFile.readAsString();
      await paths.profileFile.writeAsString('{"schemaVersion":99}');
      final replacement = LetterSignature(
        name: 'New',
        original: original,
        png: SignatureProcessor.process(original, 250),
        threshold: 250,
      );
      await expectLater(
        repo.saveSignature(previous, replacement),
        throwsFormatException,
      );
      expect(paths.profileMediaDirectory.listSync(), hasLength(1));
      await paths.profileFile.writeAsString(profile);
      expect((await repo.loadSignature())!.png, value.png);
    });
    test('Failed save preserves draft and saved value', () async {
      await container.read(coverLetterProvider.future);
      final notifier = container.read(coverLetterProvider.notifier);
      notifier.edit('Draft');
      await paths.applicationFile.writeAsString('{"schemaVersion":99}');
      await expectLater(notifier.save(), throwsFormatException);
      final state = container.read(coverLetterProvider).requireValue;
      expect(state.saving, isFalse);
      expect(state.draft, 'Draft');
      expect(state.saved, isEmpty);
    });
    test('Signature defaults, reuse, replacement, original and removal are independent of text', () async {
      await container
          .read(personalDataRepositoryProvider)
          .save(const PersonalData(firstName: 'Ada', lastName: 'Test'));
      expect((await container.read(signatureProvider.future)).name, 'Ada Test');
      final bytes = sample();
      final notifier = container.read(signatureProvider.notifier);
      await notifier.save(
        LetterSignature(
          name: 'A. Test',
          original: bytes,
          png: SignatureProcessor.process(bytes, 235),
        ),
      );
      expect(await paths.applicationFile.exists(), isFalse);
      final repo = container.read(coverLetterRepositoryProvider);
      await repo.saveText('First');
      await repo.saveText('');
      await repo.saveText('Next');
      final saved = (await repo.loadSignature())!;
      expect(saved.name, 'A. Test');
      expect(saved.original, bytes);
      expect(saved.png, SignatureProcessor.process(bytes, 235));
      await notifier.save(
        LetterSignature(
          name: saved.name,
          original: saved.original,
          png: SignatureProcessor.process(saved.original!, 250),
          threshold: 250,
        ),
      );
      final replaced = (await repo.loadSignature())!;
      expect(replaced.directory, isNot(saved.directory));
      expect(replaced.threshold, 250);
      expect(paths.profileMediaDirectory.listSync(), hasLength(1));
      await notifier.save(const LetterSignature(name: 'A. Test'));
      expect(paths.profileMediaDirectory.listSync(), isEmpty);
      expect((await repo.loadSignature())!.png, isNull);
      expect(await repo.loadText(), 'Next');
      expect(
        (await container
            .read(profileStorageProvider)
            .readSection('personalData')),
        isNotNull,
      );
    });
  });
}
