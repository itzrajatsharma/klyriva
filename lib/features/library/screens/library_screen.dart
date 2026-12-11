import 'package:flutter/material.dart';
import 'package:klyriva/core/theme/app_colors.dart';
import '../../documents/controllers/document_controller.dart';
import '../../documents/models/document_model.dart';
import '../../documents/screens/document_viewer_placeholder_screen.dart';
import '../../home/widgets/document_empty_state.dart';

/// Fully functional Document Library screen.
/// Adheres strictly to Klyriva design standards while implementing:
/// - List of all imported documents
/// - Document display name, type badge, size, import date
/// - Sort by recent
/// - Search / filter integration
/// - Empty state with picker trigger
/// - Document options: Open, Delete with confirmation
class LibraryScreen extends StatefulWidget {
  final DocumentController controller;
  final VoidCallback? onSwitchToHome;

  const LibraryScreen({
    super.key,
    required this.controller,
    this.onSwitchToHome,
  });

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDocument(DocumentModel document) async {
    await widget.controller.openDocument(document);
    if (!mounted) return;
    Navigator.of(context).push(DocumentViewerPlaceholderScreen.route(document));
  }

  void _pickNewDocument() async {
    final result = await widget.controller.pickAndImportDocument();
    if (!mounted) return;

    if (result.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage!),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (result.isDuplicate && result.document != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Document already exists in Library: ${result.document!.displayName}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _openDocument(result.document!);
    } else if (result.isSuccess && result.document != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Imported "${result.document!.displayName}" successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _openDocument(result.document!);
    }
  }

  void _confirmDelete(DocumentModel document) {
    showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Document',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Are you sure you want to permanently delete "${document.displayName}"? This will remove the file from app storage.',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ).then((confirmed) async {
      if (confirmed == true) {
        final success = await widget.controller.deleteDocument(document.id);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Deleted "${document.displayName}"'
                  : 'Failed to delete "${document.displayName}"',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final documents = widget.controller.filteredDocuments;
        final hasActiveSearch = widget.controller.searchQuery.isNotEmpty;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Library',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                      ),
                      IconButton(
                        onPressed: _pickNewDocument,
                        tooltip: 'Import Document',
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryAccentSubtle,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: AppColors.primaryAccent,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Organize and browse your saved document collections.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar inside Library
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.search_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) => widget.controller.setSearchQuery(val),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: const InputDecoration(
                              hintText: 'Search library...',
                              hintStyle: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              widget.controller.setSearchQuery('');
                            },
                            child: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Documents List or Empty State
                  Expanded(
                    child: widget.controller.isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryAccent,
                            ),
                          )
                        : documents.isEmpty
                            ? Center(
                                child: hasActiveSearch
                                    ? Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.search_off_rounded,
                                            size: 48,
                                            color: AppColors.textSecondary,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'No results for "${widget.controller.searchQuery}"',
                                            style: const TextStyle(
                                              color: AppColors.textPrimary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          const Text(
                                            'Try searching for another filename or extension.',
                                            style: TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      )
                                    : DocumentEmptyState(
                                        onOpenDocument: _pickNewDocument,
                                      ),
                              )
                            : Container(
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: AppColors.shadow,
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListView.separated(
                                  itemCount: documents.length,
                                  separatorBuilder: (_, _) => const Divider(
                                    height: 1,
                                    indent: 58,
                                    color: AppColors.borderSubtle,
                                  ),
                                  itemBuilder: (context, index) {
                                    final doc = documents[index];
                                    return _buildLibraryItem(doc);
                                  },
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLibraryItem(DocumentModel doc) {
    return InkWell(
      onTap: () => _openDocument(doc),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primaryAccentSubtle,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                doc.type == DocumentType.pdf
                    ? Icons.picture_as_pdf_outlined
                    : Icons.image_outlined,
                size: 22,
                color: AppColors.primaryAccent,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.displayName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${doc.formattedDate} • ${doc.formattedSize} • ${doc.type.displayName}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
              color: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (val) {
                if (val == 'open') {
                  _openDocument(doc);
                } else if (val == 'delete') {
                  _confirmDelete(doc);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'open',
                  child: Row(
                    children: [
                      Icon(Icons.file_open_outlined, size: 18, color: AppColors.textPrimary),
                      SizedBox(width: 10),
                      Text('Open', style: TextStyle(color: AppColors.textPrimary, fontSize: 13.5)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                      SizedBox(width: 10),
                      Text('Delete', style: TextStyle(color: Color(0xFFEF4444), fontSize: 13.5)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
