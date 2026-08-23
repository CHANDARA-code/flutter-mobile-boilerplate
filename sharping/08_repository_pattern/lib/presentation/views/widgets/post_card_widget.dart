import 'package:flutter/material.dart';
import '../../../core/design_system/components/app_badge.dart';
import '../../../core/design_system/components/app_card.dart';
import '../../../core/design_system/tokens/app_colors.dart';
import '../../../core/design_system/tokens/app_spacing.dart';
import '../../../core/extensions/extensions.dart';
import '../../../models/post_model.dart';

class PostCardWidget extends StatelessWidget {
  const PostCardWidget({
    super.key,
    required this.post,
    required this.onToggleFavorite,
    required this.onDelete,
  });
  final PostModel post;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;

  AppBadgeVariant _getOriginBadgeVariant(String origin) {
    if (origin.contains('RAM') || origin.contains('L1')) {
      return AppBadgeVariant.ram;
    } else if (origin.contains('Disk') || origin.contains('L2')) {
      return AppBadgeVariant.disk;
    }
    return AppBadgeVariant.cloud;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  post.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    height: 1.3,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  post.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: post.isFavorite ? AppColors.error : Colors.grey.shade400,
                ),
                onPressed: onToggleFavorite,
              ),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(Icons.delete_outline, color: Colors.grey.shade400, size: 20),
                tooltip: l10n.delete,
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            post.body,
            style: TextStyle(
              fontSize: 14,
              color: context.isDarkMode
                  ? AppColors.gray300
                  : AppColors.gray700,
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.account_circle_outlined, size: 16, color: AppColors.gray400),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      post.author,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.gray500),
                    ),
                  ),
                ],
              ),
              AppBadge(
                label: post.dataSourceOrigin,
                variant: _getOriginBadgeVariant(post.dataSourceOrigin),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
