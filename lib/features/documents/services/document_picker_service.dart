import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../models/document_model.dart';
import 'document_repository.dart';
import 'file_storage_service.dart';

/// Result object returned by the document picker service.
class PickDocumentResult {
  final DocumentModel? document;
  final bool isCancelled;
  final bool isDuplicate;
  final String? errorMessage;

  const PickDocumentResult({
    this.document,
    this.isCancelled = false,
    this.isDuplicate = false,
    this.errorMessage,
  });

  bool get isSuccess => document != null && errorMessage == null && !isCancelled;
}

/// Service that leverages the native file picker (Storage Access Framework on Android)
/// and manages safe import, checksum deduplication, and persistence.
class DocumentPickerService {
  final FileStorageService _storageService;
  final DocumentRepository _repository;
  final Uuid _uuid = const Uuid();

  /// Supported file extensions in Module 2 (extensible for future formats)
  static const List<String> allowedExtensions = [
    'pdf',
    'jpg',
    'jpeg',
    'png',
    'webp',
  ];

  DocumentPickerService({
    FileStorageService? storageService,
    DocumentRepository? repository,
  })  : _storageService = storageService ?? FileStorageService(),
        _repository = repository ?? DocumentRepository(storageService: storageService);

  /// Launches the native document picker.
  /// Handles cancellation, unsupported files, empty files, and duplicates.
  Future<PickDocumentResult> pickAndImportDocument() async {
    try {
      final PlatformFile? platformFile = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: allowedExtensions,
      );

      if (platformFile == null) {
        return const PickDocumentResult(isCancelled: true);
      }

      final sourcePath = platformFile.path;

      if (sourcePath == null || sourcePath.isEmpty) {
        return const PickDocumentResult(
          errorMessage: 'Unable to resolve the file path from device storage.',
        );
      }

      final sourceFile = File(sourcePath);
      if (!await sourceFile.exists()) {
        return const PickDocumentResult(
          errorMessage: 'Selected file could not be accessed or does not exist.',
        );
      }

      // Check file size (reject completely empty files)
      final size = await sourceFile.length();
      if (size == 0) {
        return const PickDocumentResult(
          errorMessage: 'The selected file is empty (0 bytes) and cannot be opened.',
        );
      }

      // Validate extension
      final originalName = platformFile.name.isNotEmpty
          ? platformFile.name
          : p.basename(sourcePath);
      final rawExtension = p.extension(originalName).replaceAll('.', '').toLowerCase();

      if (!allowedExtensions.contains(rawExtension)) {
        return PickDocumentResult(
          errorMessage: 'Unsupported file type (.$rawExtension). Please select a PDF or image.',
        );
      }

      // Calculate sha256 checksum to detect identical document imports
      final checksum = await _storageService.calculateChecksum(sourceFile);

      // Check if this identical document was already imported
      final existingDoc = await _repository.findByChecksum(checksum);
      if (existingDoc != null && await _storageService.fileExists(existingDoc.localPath)) {
        // Reuse existing record and update lastOpenedAt
        final updatedDoc = await _repository.markAsOpened(existingDoc.id);
        return PickDocumentResult(
          document: updatedDoc ?? existingDoc,
          isDuplicate: true,
        );
      }

      // Copy file to app-managed storage with collision-resistant filename
      final savedFile = await _storageService.saveFileToAppStorage(
        sourceFile: sourceFile,
        originalFileName: originalName,
      );

      final newDoc = DocumentModel(
        id: _uuid.v4(),
        displayName: originalName,
        localPath: savedFile.path,
        extension: rawExtension,
        type: DocumentType.fromExtension(rawExtension),
        byteSize: size,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
        sha256Checksum: checksum,
      );

      await _repository.saveDocument(newDoc);

      return PickDocumentResult(document: newDoc);
    } catch (e) {
      return PickDocumentResult(
        errorMessage: 'An error occurred while picking the document: ${e.toString()}',
      );
    }
  }
}
