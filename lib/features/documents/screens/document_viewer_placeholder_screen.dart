import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/document_model.dart';

/// Screen acting as the clean integration point for Module 3 (PDF Viewer).
/// Clearly indicates it is the transition target for Module 3 while displaying
/// exact document metadata, safe preview info, and actions without pretending
/// to be a full PDF rendering engine.
class DocumentViewerPlaceholderScreen extends StatelessWidget {
  final DocumentModel document;

  const DocumentViewerPlaceholderScreen({
    super.key,
    required this.document,
  });

  static Route<void> route(DocumentModel document) {
    return MaterialPageRoute<void>(
      builder: (_) => DocumentViewerPlaceholderScreen(document: document),
    );
  }

  @override
  Widget build(BuildContext context) {
    final file = File(document.localPath);
    final exists = file.existsSync();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(
          document.displayName,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              // Document Icon preview badge
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.primaryAccentSubtle,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(
                  document.type == DocumentType.pdf
                      ? Icons.picture_as_pdf_rounded
                      : Icons.image_rounded,
                  size: 38,
                  color: AppColors.primaryAccent,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                document.displayName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${document.type.displayName.toUpperCase()} • ${document.formattedSize}',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),

              // Module 3 Transition Notice
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.info_outline, color: AppColors.primaryAccent, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Module 3 Integration Point',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Document file has been verified, copied to secure app storage, and metadata recorded. Full PDF rendering and reading tools will be enabled in Module 3.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Metadata details table
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _buildMetaRow('File Status', exists ? 'Available on disk' : 'Missing',
                        valueColor: exists ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildMetaRow('Format', document.extension.toUpperCase()),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildMetaRow('Size', document.formattedSize),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildMetaRow('Import Date', document.importedAt.toString().split('.').first),
                    const Divider(height: 1, color: AppColors.borderSubtle),
                    _buildMetaRow('Last Opened', document.lastOpenedAt.toString().split('.').first),
                    if (document.sha256Checksum != null) ...[
                      const Divider(height: 1, color: AppColors.borderSubtle),
                      _buildMetaRow(
                        'Checksum',
                        '${document.sha256Checksum!.substring(0, 16)}...',
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),
              // If it's an image and exists, we can show a thumbnail
              if (document.type == DocumentType.image && exists)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    file,
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetaRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
