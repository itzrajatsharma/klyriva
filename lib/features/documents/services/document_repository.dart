import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/document_model.dart';
import 'file_storage_service.dart';

/// Repository managing persistence of document records, querying,
/// duplicate checking by checksum/path, and updates.
class DocumentRepository {
  static const String _documentsPrefKey = 'klyriva_persisted_documents_v1';
  final FileStorageService _storageService;
  final SharedPreferences? _prefsInstance;

  DocumentRepository({
    FileStorageService? storageService,
    SharedPreferences? prefs,
  })  : _storageService = storageService ?? FileStorageService(),
        _prefsInstance = prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefsInstance ?? await SharedPreferences.getInstance();
  }

  /// Loads all saved documents from local storage.
  /// Automatically validates file existence and cleans up stale records
  /// if files were deleted outside the app.
  Future<List<DocumentModel>> getAllDocuments() async {
    final prefs = await _getPrefs();
    final rawJson = prefs.getString(_documentsPrefKey);
    if (rawJson == null || rawJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(rawJson) as List<dynamic>;
      final list = decoded
          .map((item) => DocumentModel.fromJson(item as Map<String, dynamic>))
          .toList();

      // Verify files still exist on disk and filter/clean stale records
      final validList = <DocumentModel>[];
      var hasStaleEntries = false;

      for (final doc in list) {
        final exists = await _storageService.fileExists(doc.localPath);
        if (exists) {
          validList.add(doc);
        } else {
          hasStaleEntries = true;
        }
      }

      if (hasStaleEntries) {
        await _saveList(prefs, validList);
      }

      // Sort by lastOpenedAt descending (most recently accessed first)
      validList.sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
      return validList;
    } catch (_) {
      return [];
    }
  }

  /// Returns recent documents, capped to the requested limit.
  Future<List<DocumentModel>> getRecentDocuments({int limit = 10}) async {
    final all = await getAllDocuments();
    if (all.length <= limit) return all;
    return all.sublist(0, limit);
  }

  /// Finds an existing document matching the checksum, preventing duplicate files.
  Future<DocumentModel?> findByChecksum(String checksum) async {
    final docs = await getAllDocuments();
    for (final doc in docs) {
      if (doc.sha256Checksum == checksum) {
        return doc;
      }
    }
    return null;
  }

  /// Finds a document by its ID.
  Future<DocumentModel?> findById(String id) async {
    final docs = await getAllDocuments();
    for (final doc in docs) {
      if (doc.id == id) {
        return doc;
      }
    }
    return null;
  }

  /// Inserts or updates a document in persistent storage.
  Future<void> saveDocument(DocumentModel document) async {
    final prefs = await _getPrefs();
    final all = await getAllDocuments();

    final existingIndex = all.indexWhere((d) => d.id == document.id);
    if (existingIndex >= 0) {
      all[existingIndex] = document;
    } else {
      all.insert(0, document);
    }

    await _saveList(prefs, all);
  }

  /// Updates the last opened timestamp of a document and brings it to top.
  Future<DocumentModel?> markAsOpened(String id) async {
    final prefs = await _getPrefs();
    final all = await getAllDocuments();
    final index = all.indexWhere((d) => d.id == id);
    if (index >= 0) {
      final updated = all[index].copyWith(lastOpenedAt: DateTime.now());
      all[index] = updated;
      // Re-sort
      all.sort((a, b) => b.lastOpenedAt.compareTo(a.lastOpenedAt));
      await _saveList(prefs, all);
      return updated;
    }
    return null;
  }

  /// Removes a document record and optionally deletes the physical file.
  Future<bool> deleteDocument(String id, {bool deletePhysicalFile = true}) async {
    final prefs = await _getPrefs();
    final all = await getAllDocuments();
    final index = all.indexWhere((d) => d.id == id);
    if (index >= 0) {
      final doc = all.removeAt(index);
      await _saveList(prefs, all);

      if (deletePhysicalFile) {
        await _storageService.deleteFile(doc.localPath);
      }
      return true;
    }
    return false;
  }

  Future<void> _saveList(SharedPreferences prefs, List<DocumentModel> list) async {
    final jsonString = jsonEncode(list.map((d) => d.toJson()).toList());
    await prefs.setString(_documentsPrefKey, jsonString);
  }
}
