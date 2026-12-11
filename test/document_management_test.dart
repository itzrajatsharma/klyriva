import 'package:flutter_test/flutter_test.dart';
import 'package:klyriva/features/documents/models/document_model.dart';
import 'package:klyriva/features/documents/services/document_repository.dart';
import 'package:klyriva/features/documents/services/file_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeFileStorageService extends FileStorageService {
  final Set<String> existingFiles = {};

  @override
  Future<bool> fileExists(String path) async {
    return existingFiles.contains(path);
  }

  @override
  Future<bool> deleteFile(String path) async {
    return existingFiles.remove(path);
  }

  @override
  Future<int> getFileSize(String path) async {
    return 1024;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DocumentModel', () {
    test('serializes and deserializes to/from JSON correctly', () {
      final now = DateTime.now();
      final doc = DocumentModel(
        id: 'doc-123',
        displayName: 'sample_report.pdf',
        localPath: '/data/user/0/klyriva/sample_report.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 1048576, // 1 MB
        importedAt: now,
        lastOpenedAt: now,
        sha256Checksum: 'abcdef123456',
        metadata: {'author': 'Klyriva'},
      );

      final json = doc.toJson();
      final reconstructed = DocumentModel.fromJson(json);

      expect(reconstructed.id, doc.id);
      expect(reconstructed.displayName, doc.displayName);
      expect(reconstructed.localPath, doc.localPath);
      expect(reconstructed.type, DocumentType.pdf);
      expect(reconstructed.byteSize, doc.byteSize);
      expect(reconstructed.formattedSize, '1.0 MB');
      expect(reconstructed.sha256Checksum, doc.sha256Checksum);
    });

    test('correctly parses image extensions', () {
      expect(DocumentType.fromExtension('jpg'), DocumentType.image);
      expect(DocumentType.fromExtension('png'), DocumentType.image);
      expect(DocumentType.fromExtension('webp'), DocumentType.image);
      expect(DocumentType.fromExtension('pdf'), DocumentType.pdf);
      expect(DocumentType.fromExtension('docx'), DocumentType.other);
    });

    test('formats sizes accurately', () {
      final docBytes = DocumentModel(
        id: '1',
        displayName: 'test.pdf',
        localPath: '',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 500,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
      );
      expect(docBytes.formattedSize, '500 B');

      final docKB = docBytes.copyWith(byteSize: 2048);
      expect(docKB.formattedSize, '2.0 KB');

      final docMB = docBytes.copyWith(byteSize: 5 * 1024 * 1024);
      expect(docMB.formattedSize, '5.0 MB');
    });
  });

  group('DocumentRepository', () {
    late FakeFileStorageService fakeStorage;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      fakeStorage = FakeFileStorageService();
    });

    test('saves and loads documents', () async {
      final repo = DocumentRepository(storageService: fakeStorage);

      fakeStorage.existingFiles.add('/path/to/doc1.pdf');
      final doc1 = DocumentModel(
        id: '1',
        displayName: 'Doc 1.pdf',
        localPath: '/path/to/doc1.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 2048,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
        sha256Checksum: 'hash1',
      );

      await repo.saveDocument(doc1);
      final list = await repo.getAllDocuments();
      expect(list.length, 1);
      expect(list.first.displayName, 'Doc 1.pdf');
    });

    test('deduplicates and finds by checksum', () async {
      final repo = DocumentRepository(storageService: fakeStorage);

      fakeStorage.existingFiles.add('/path/to/doc1.pdf');
      final doc1 = DocumentModel(
        id: '1',
        displayName: 'Doc 1.pdf',
        localPath: '/path/to/doc1.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 2048,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
        sha256Checksum: 'hash123',
      );

      await repo.saveDocument(doc1);

      final found = await repo.findByChecksum('hash123');
      expect(found, isNotNull);
      expect(found!.id, '1');

      final notFound = await repo.findByChecksum('different_hash');
      expect(notFound, isNull);
    });

    test('cleans stale records when physical file no longer exists', () async {
      final repo = DocumentRepository(storageService: fakeStorage);

      final doc1 = DocumentModel(
        id: '1',
        displayName: 'Missing.pdf',
        localPath: '/missing/path.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 2048,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
      );

      // Do not add to fakeStorage.existingFiles
      await repo.saveDocument(doc1);

      final list = await repo.getAllDocuments();
      // Should detect file is missing and purge stale record
      expect(list.isEmpty, true);
    });

    test('deletes document and deletes physical file', () async {
      final repo = DocumentRepository(storageService: fakeStorage);

      fakeStorage.existingFiles.add('/path/to/doc.pdf');
      final doc = DocumentModel(
        id: '10',
        displayName: 'DeleteMe.pdf',
        localPath: '/path/to/doc.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 2048,
        importedAt: DateTime.now(),
        lastOpenedAt: DateTime.now(),
      );

      await repo.saveDocument(doc);
      expect(fakeStorage.existingFiles.contains('/path/to/doc.pdf'), true);

      final deleted = await repo.deleteDocument('10', deletePhysicalFile: true);
      expect(deleted, true);
      expect(fakeStorage.existingFiles.contains('/path/to/doc.pdf'), false);

      final remaining = await repo.getAllDocuments();
      expect(remaining.isEmpty, true);
    });

    test('updates last opened timestamp and moves to front', () async {
      final repo = DocumentRepository(storageService: fakeStorage);

      fakeStorage.existingFiles.addAll(['/path/1.pdf', '/path/2.pdf']);
      final doc1 = DocumentModel(
        id: '1',
        displayName: 'First.pdf',
        localPath: '/path/1.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 100,
        importedAt: DateTime.now().subtract(const Duration(hours: 2)),
        lastOpenedAt: DateTime.now().subtract(const Duration(hours: 2)),
      );
      final doc2 = DocumentModel(
        id: '2',
        displayName: 'Second.pdf',
        localPath: '/path/2.pdf',
        extension: 'pdf',
        type: DocumentType.pdf,
        byteSize: 100,
        importedAt: DateTime.now().subtract(const Duration(hours: 1)),
        lastOpenedAt: DateTime.now().subtract(const Duration(hours: 1)),
      );

      await repo.saveDocument(doc1);
      await repo.saveDocument(doc2);

      // doc2 is currently first
      var docs = await repo.getAllDocuments();
      expect(docs.first.id, '2');

      // Now open doc1
      await repo.markAsOpened('1');
      docs = await repo.getAllDocuments();
      expect(docs.first.id, '1');
    });
  });
}
