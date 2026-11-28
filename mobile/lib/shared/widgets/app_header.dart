import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key, required this.subtitle});

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.obsidian,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.shield,
                  color: AppColors.lime,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SafeRoute', style: text.headlineMedium),
                  Text(
                    subtitle.toUpperCase(),
                    style: text.labelSmall?.copyWith(color: AppColors.slate),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
