import 'package:flutter/material.dart';

class ShimmerBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final bool isCircle;

  const ShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8.0,
    this.isCircle = false,
  });

  const ShimmerBox.circular({
    super.key,
    required double size,
  })  : width = size,
        height = size,
        borderRadius = size / 2,
        isCircle = true;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            shape: widget.isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: widget.isCircle
                ? null
                : BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-2.0 + 4.0 * _controller.value, 0),
              end: Alignment(-1.0 + 4.0 * _controller.value, 0),
              colors: const [
                Color(0xFFE2E6EB),
                Color(0xFFF5F7FA),
                Color(0xFFE2E6EB),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Skeleton phỏng theo thẻ công thức `_buildRecipeCard` ở Trang chủ
class RecipeCardSkeleton extends StatelessWidget {
  const RecipeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShimmerBox(
            width: double.infinity,
            height: 160,
            borderRadius: 12,
          ),
          const SizedBox(height: 12),
          const ShimmerBox(
            width: 200,
            height: 18,
            borderRadius: 4,
          ),
          const SizedBox(height: 8),
          const ShimmerBox(
            width: double.infinity,
            height: 14,
            borderRadius: 4,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  ShimmerBox(width: 60, height: 14, borderRadius: 4),
                  SizedBox(width: 16),
                  ShimmerBox(width: 60, height: 14, borderRadius: 4),
                ],
              ),
              ShimmerBox.circular(size: 24),
            ],
          ),
        ],
      ),
    );
  }
}

/// Danh sách các thẻ skeleton đang tải
class RecipeListSkeleton extends StatelessWidget {
  final int count;
  const RecipeListSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(count, (_) => const RecipeCardSkeleton()),
    );
  }
}

/// Skeleton thẻ nguyên liệu tủ lạnh
class PantryItemSkeleton extends StatelessWidget {
  const PantryItemSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF222232),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const ShimmerBox(
            width: 50,
            height: 50,
            borderRadius: 10,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                ShimmerBox(width: 140, height: 16, borderRadius: 4),
                SizedBox(height: 8),
                ShimmerBox(width: 90, height: 12, borderRadius: 4),
              ],
            ),
          ),
          const ShimmerBox(
            width: 60,
            height: 24,
            borderRadius: 12,
          ),
        ],
      ),
    );
  }
}

