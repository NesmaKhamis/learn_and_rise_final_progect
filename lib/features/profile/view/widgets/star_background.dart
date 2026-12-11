import '../../../../core/imports/common_imports.dart';

class StarBackground extends StatelessWidget {
  const StarBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Top Row
        _buildStar(top: 60, right: 30, color: const Color(0xFFF58220)),
        _buildStar(top: 55, right: 100, color: const Color(0xFF1E40AF)),
        _buildStar(top: 65, right: 170, color: const Color(0xFFF58220)),
        _buildStar(top: 55, right: 240, color: const Color(0xFFF58220)),
        _buildStar(top: 45, right: 300, color: const Color(0xFF1E40AF)),
        _buildStar(top: 40, right: 360, color: const Color(0xFF1E40AF)),

        // Mid Row
        _buildStar(top: 105, right: 80, color: const Color(0xFFF58220)),
        _buildStar(top: 90, right: 320, color: const Color(0xFFF58220)),
        _buildStar(top: 140, right: 50, color: const Color(0xFF1E40AF)),
        _buildStar(top: 140, right: 360, color: const Color(0xFF1E40AF)),
      ],
    );
  }

  Widget _buildStar({
    required double top,
    required double right,
    required Color color,
  }) {
    return Positioned(
      top: top,
      right: right,
      child: Icon(Icons.star_rounded, color: color, size: 22),
    );
  }
}
