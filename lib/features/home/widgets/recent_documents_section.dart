import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../documents/models/document_model.dart';
import 'document_empty_state.dart';

/// Clean and readable Recent Documents section featuring:
/// - Title & "See all" action
/// - Structured items with proper file type icons, dates, sizes, and more-options menu
/// - Clear empty state when no documents are loaded
class RecentDocumentsSection extends StatelessWidget {
  final List<DocumentModel> documents;
  final VoidCallback? onOpenDocument;
  final VoidCallback? onSeeAll;
  final ValueChanged<DocumentModel>? onSelectDocument;
  final ValueChanged<DocumentModel>? onDeleteDocument;

  const RecentDocumentsSection({
    super.key,
    this.documents = const [],
    this.onOpenDocument,
    this.onSeeAll,
    this.onSelectDocument,
    this.onDeleteDocument,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header with "See all" action
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Documents',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primaryAccent,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                children: [
                  Text(
                    'See all',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (documents.isEmpty)
          DocumentEmptyState(onOpenDocument: onOpenDocument)
        else
          Container(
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
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: documents.length,
              separatorBuilder: (_, index) => const Divider(
                height: 1,
                indent: 58,
                color: AppColors.borderSubtle,
              ),
              itemBuilder: (context, index) {
                final doc = documents[index];
                return _buildDocumentTile(context, doc);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildDocumentTile(BuildContext context, DocumentModel doc) {
    return InkWell(
      onTap: () => onSelectDocument?.call(doc),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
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
                    '${doc.formattedDate} • ${doc.formattedSize}',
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
                  onSelectDocument?.call(doc);
                } else if (val == 'delete') {
                  onDeleteDocument?.call(doc);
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
