import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../documents/controllers/document_controller.dart';
import '../../documents/models/document_model.dart';
import '../../documents/screens/document_viewer_placeholder_screen.dart';
import '../widgets/home_header.dart';
import '../widgets/open_document_button.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/quick_tools_section.dart';
import '../widgets/recent_documents_section.dart';

/// The refined Home screen of Klyriva.
/// Adheres strictly to the brand hierarchy:
/// A. Brand header with incognito logo & "Read. Reveal. Understand."
/// B. Primary action ("Open Document" card)
/// C. Modern search field
/// D. Tools & discovery shortcuts
/// E. Recent Documents with "See all" and empty state
class HomeScreen extends StatelessWidget {
  final VoidCallback? onSettingsPressed;
  final VoidCallback? onNavigateToLibrary;
  final DocumentController controller;

  const HomeScreen({
    super.key,
    this.onSettingsPressed,
    this.onNavigateToLibrary,
    required this.controller,
  });

  void _openDocument(BuildContext context, DocumentModel document) async {
    await controller.openDocument(document);
    if (!context.mounted) return;
    Navigator.of(context).push(DocumentViewerPlaceholderScreen.route(document));
  }

  void _pickAndOpenDocument(BuildContext context) async {
    final result = await controller.pickAndImportDocument();
    if (!context.mounted) return;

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
      _openDocument(context, result.document!);
    } else if (result.isSuccess && result.document != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Imported "${result.document!.displayName}" successfully.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _openDocument(context, result.document!);
    }
  }

  void _confirmDelete(BuildContext context, DocumentModel document) {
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
        final success = await controller.deleteDocument(document.id);
        if (!context.mounted) return;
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
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeHeader(onSettingsPressed: onSettingsPressed),
              const SizedBox(height: 22),
              OpenDocumentButton(
                onPressed: () => _pickAndOpenDocument(context),
              ),
              const SizedBox(height: 18),
              SearchBarWidget(
                onChanged: (query) {
                  controller.setSearchQuery(query);
                  if (query.isNotEmpty) {
                    onNavigateToLibrary?.call();
                  }
                },
              ),
              const SizedBox(height: 26),
              const QuickToolsSection(),
              const SizedBox(height: 26),
              AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  return RecentDocumentsSection(
                    documents: controller.recentDocuments,
                    onOpenDocument: () => _pickAndOpenDocument(context),
                    onSeeAll: onNavigateToLibrary,
                    onSelectDocument: (doc) => _openDocument(context, doc),
                    onDeleteDocument: (doc) => _confirmDelete(context, doc),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
