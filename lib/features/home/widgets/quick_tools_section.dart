import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

/// Shortcuts section displaying the 4 core tools:
/// Circle & Search, AI Summarize, Convert Files, and OCR Scan.
class QuickToolsSection extends StatelessWidget {
  const QuickToolsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tools & Discovery',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _buildToolItem(
                context,
                icon: Icons.highlight_alt_rounded,
                iconColor: AppColors.primaryAccent,
                bgColor: AppColors.primaryAccentSubtle,
                title: 'Circle & Search',
                subtitle: 'Visual lookup',
                onTapMessage: 'Circle & Search will be available with the reader.',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildToolItem(
                context,
                icon: Icons.auto_awesome_rounded,
                iconColor: AppColors.accentViolet,
                bgColor: AppColors.accentVioletSubtle,
                title: 'AI Summarize',
                subtitle: 'Key takeaways',
                onTapMessage: 'AI Summarize will be enabled in upcoming modules.',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildToolItem(
                context,
                icon: Icons.sync_alt_rounded,
                iconColor: AppColors.primaryAccent,
                bgColor: AppColors.primaryAccentSubtle,
                title: 'Convert Files',
                subtitle: 'PDF & formats',
                onTapMessage: 'File conversion tools will be available soon.',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildToolItem(
                context,
                icon: Icons.document_scanner_rounded,
                iconColor: AppColors.accentViolet,
                bgColor: AppColors.accentVioletSubtle,
                title: 'OCR Scan',
                subtitle: 'Text extraction',
                onTapMessage: 'OCR Scan will be available in Module 2.',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToolItem(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required String onTapMessage,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(onTapMessage),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 22, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
