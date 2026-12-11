import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'klyriva_logo.dart';

/// Top brand header presenting Klyriva's incognito logo, name,
/// exact tagline "Read. Reveal. Understand.", and a settings shortcut.
class HomeHeader extends StatelessWidget {
  final VoidCallback? onSettingsPressed;

  const HomeHeader({
    super.key,
    this.onSettingsPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Brand Identity Bar + Settings Shortcut
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const KlyrivaLogo(size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Klyriva',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Read. Reveal. Understand.',
                    style: TextStyle(
                      color: AppColors.primaryAccent,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.1,
                    ),
                  ),
                ],
              ),
            ),
            // Settings shortcut
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onSettingsPressed ??
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Settings shortcut tapped.'),
                          behavior: SnackBarBehavior.floating,
                          duration: Duration(seconds: 1),
                        ),
                      );
                    },
                borderRadius: BorderRadius.circular(10),
                child: Ink(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                    boxShadow: const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.settings_outlined,
                    size: 21,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        // Welcoming Headline with clear readable typography
        const Text(
          'Document Workspace',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore, analyze, and read documents with clarity.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
