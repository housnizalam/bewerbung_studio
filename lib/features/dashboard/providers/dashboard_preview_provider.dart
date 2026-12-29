import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../document_engine/models/document_data.dart';
import '../../../document_engine/services/pdf_service.dart';
import '../../design/models/document_design.dart';
import '../../personal_data/models/personal_data.dart';
import '../../personal_data/providers/personal_data_provider.dart';

// SECTION: Read saved media for the dashboard's profile and template sample.
final dashboardPhotoProvider = FutureProvider.autoDispose
    .family<Uint8List?, String>((ref, path) async {
      if (path.isEmpty) return null;
      final service = ref.watch(profilePhotoServiceProvider);
      try {
        return await service.resolvePhoto(path).readAsBytes();
      } on FileSystemException {
        return null;
      } on FormatException {
        return null;
      }
    });

typedef TemplateSample = ({
  DocumentDesign design,
  PersonalData person,
  String language,
});

final dashboardTemplatePreviewProvider = FutureProvider.autoDispose
    .family<Uint8List?, TemplateSample>((ref, sample) async {
      final photo = ref.watch(
        dashboardPhotoProvider(sample.person.photoPath).future,
      );
      final info = await Printing.info();
      if (!info.canRaster || !ref.mounted) return null;
      final data = DocumentData(
        personalData: sample.person,
        languageCode: sample.language,
        photoBytes: await photo,
      );
      // Show the saved template's generated cover as a design sample. The mode
      // shown beside it and the full export both use the actual saved cover mode.
      if (!ref.mounted) return null;
      final result = await PdfService().generate(
        data,
        sample.design.copyWith(mode: CoverMode.template),
      );
      if (!ref.mounted) return null;
      final first = await Printing.raster(
        result.bytes,
        pages: const [0],
        dpi: 48,
      ).first;
      return first.toPng();
    });
