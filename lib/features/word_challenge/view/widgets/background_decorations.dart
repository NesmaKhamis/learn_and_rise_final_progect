import '../../../../core/imports/common_imports.dart';

class BackgroundDecorations extends StatelessWidget {
  const BackgroundDecorations({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: Stack(
        children: [
          _buildAlignedStar(
            alignment: const Alignment(-0.8, -0.8),
            color: const Color(0xFFFFB74D),
            size: 22,
          ),

          _buildAlignedStar(
            alignment: const Alignment(-0.4, -0.9),
            color: const Color(0xFF81D4FA),
            size: 20,
          ),

          _buildAlignedStar(
            alignment: const Alignment(0.3, -0.78),
            color: Colors.red,
            size: 24,
          ),

          _buildAlignedStar(
            alignment: const Alignment(-0.3, -0.7),
            color: const Color(0xFF1A237E),
            size: 20,
          ),

          _buildAlignedStar(
            alignment: const Alignment(0.8, -0.7),
            color: const Color(0xFFE57373),
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildAlignedStar({
    required Alignment alignment,
    required Color color,
    required double size,
  }) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.all(10.r),
        child: StarIcon(color: color, size: size.r),
      ),
    );
  }
}

class StarIcon extends StatelessWidget {
  final Color color;
  final double size;

  const StarIcon({super.key, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.star, color: color, size: size);
  }
}
