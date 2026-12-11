import 'package:flutter/foundation.dart';
import '../models/document_model.dart';
import '../services/document_picker_service.dart';
import '../services/document_repository.dart';

/// State management controller for document collection, recent documents,
/// search filtering, and document actions.
class DocumentController extends ChangeNotifier {
  final DocumentRepository _repository;
  final DocumentPickerService _pickerService;

  List<DocumentModel> _allDocuments = [];
  List<DocumentModel> _filteredDocuments = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  DocumentController({
    DocumentRepository? repository,
    DocumentPickerService? pickerService,
  })  : _repository = repository ?? DocumentRepository(),
        _pickerService = pickerService ?? DocumentPickerService() {
    loadDocuments();
  }

  List<DocumentModel> get allDocuments => _allDocuments;
  List<DocumentModel> get filteredDocuments => _filteredDocuments;
  List<DocumentModel> get recentDocuments =>
      _allDocuments.take(5).toList(); // Up to 5 most recent for Home
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Loads and refreshes documents from persistent storage.
  Future<void> loadDocuments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _allDocuments = await _repository.getAllDocuments();
      _applySearch();
    } catch (e) {
      _errorMessage = 'Failed to load documents: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sets search filter and updates filtered list.
  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredDocuments = List.from(_allDocuments);
    } else {
      _filteredDocuments = _allDocuments.where((doc) {
        final title = doc.displayName.toLowerCase();
        final type = doc.type.displayName.toLowerCase();
        final ext = doc.extension.toLowerCase();
        return title.contains(_searchQuery) ||
            type.contains(_searchQuery) ||
            ext.contains(_searchQuery);
      }).toList();
    }
  }

  /// Launches document picker and imports the selected file.
  Future<PickDocumentResult> pickAndImportDocument() async {
    _isLoading = true;
    notifyListeners();

    try {
      final result = await _pickerService.pickAndImportDocument();
      if (result.isSuccess) {
        await loadDocuments();
      }
      return result;
    } catch (e) {
      return PickDocumentResult(
        errorMessage: 'Document import failed: $e',
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Marks a document as opened and updates timestamps and recency.
  Future<DocumentModel?> openDocument(DocumentModel document) async {
    final updated = await _repository.markAsOpened(document.id);
    await loadDocuments();
    return updated ?? document;
  }

  /// Removes document from library and permanently deletes file from disk.
  Future<bool> deleteDocument(String id) async {
    final success = await _repository.deleteDocument(id, deletePhysicalFile: true);
    if (success) {
      await loadDocuments();
    }
    return success;
  }
}
