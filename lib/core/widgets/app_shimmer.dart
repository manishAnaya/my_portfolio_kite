import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';

/// Shimmer loading skeleton — use wherever async data is loading.
class AppShimmer extends StatelessWidget {
  final double height;
  final double? width;
  final double borderRadius;

  const AppShimmer({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = 14,
  });

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor:      AppColors.bg2,
      highlightColor: AppColors.bg3,
      child: Container(
        width:  width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          color:        AppColors.bg2,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Convenience: a list of shimmer skeletons
class AppShimmerList extends StatelessWidget {
  final int    count;
  final double itemHeight;
  final double spacing;

  const AppShimmerList({
    super.key,
    this.count      = 5,
    this.itemHeight = 80,
    this.spacing    = 8,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding:           const EdgeInsets.all(16),
      itemCount:         count,
      separatorBuilder:  (_, __) => SizedBox(height: spacing),
      itemBuilder:       (_, __) => AppShimmer(height: itemHeight),
    );
  }
}
