import 'package:cds_web_app/clean/core/theme/app_spacing.dart';
import 'package:cds_web_app/clean/core/theme/palette.dart';
import 'package:flutter/material.dart';

class TableSkeletonLoader extends StatefulWidget {
  final int rowCount;

  const TableSkeletonLoader({
    super.key,
    this.rowCount = 8,
  });

  @override
  State<TableSkeletonLoader> createState() => _TableSkeletonLoaderState();
}

class _TableSkeletonLoaderState extends State<TableSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Palette.surfaceLight,
        borderRadius: AppSpacing.borderRadiusMD,
        border: Border.all(color: Palette.grey300, width: 1),
      ),
      padding: AppSpacing.paddingMD,
      child: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Row(
              children: List.generate(
                8,
                (index) => Expanded(
                  child: Padding(
                    padding: AppSpacing.paddingHorizontalSM,
                    child: _buildShimmerBox(height: 16, width: double.infinity),
                  ),
                ),
              ),
            ),
            AppSpacing.gapVerticalMD,

            // Rows
            ...List.generate(
              widget.rowCount,
              (rowIndex) => Padding(
                padding: AppSpacing.paddingVerticalSM,
                child: Row(
                  children: List.generate(
                    8,
                    (colIndex) => Expanded(
                      child: Padding(
                        padding: AppSpacing.paddingHorizontalSM,
                        child: _buildShimmerBox(
                          height: 14,
                          width: double.infinity,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerBox({required double height, required double width}) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: Palette.grey200.withOpacity(_animation.value),
            borderRadius: AppSpacing.borderRadiusSM,
          ),
        );
      },
    );
  }
}
