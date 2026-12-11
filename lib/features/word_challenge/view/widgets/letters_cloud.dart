import '../../../../core/imports/common_imports.dart';

class LettersCloud extends StatelessWidget {
  // الوظيفة التي سيتم استدعاؤها عند الضغط على حرف
  final Function(String) onLetterTap;

  const LettersCloud({super.key, required this.onLetterTap});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildAlignedLetter(
          alignment: const Alignment(-0.4, -0.9),
          char: 'ا',
          color: const Color(0xFFF8D5AC),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(0.5, -0.9),
          char: 'خ',
          color: const Color(0xFFFFEB3B),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(-0.8, -0.3),
          char: 'س',
          color: const Color(0xFFB39DDB),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(0.0, 0.1),
          char: 'ت',
          color: const Color(0xFFF48FB1),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(0.7, -0.2),
          char: 'ا',
          color: const Color(0xFFE91E63),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(-0.5, 0.8),
          char: 'د',
          color: const Color(0xFF81D4FA),
        ),
        _buildAlignedLetter(
          alignment: const Alignment(0.4, 0.9),
          char: 'م',
          color: const Color(0xFF9C27B0),
        ),
      ],
    );
  }

  Widget _buildAlignedLetter({
    required Alignment alignment,
    required String char,
    required Color color,
  }) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: () => onLetterTap(char), // نرسل الحرف للأب عند الضغط
        child: _LetterTile(char: char, color: color),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  final String char;
  final Color color;
  const _LetterTile({required this.char, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52.r,
      height: 52.r,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(15.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.3),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: PrimaryText(
          char,
          fontSize: 26.sp,
          fontWeight: FontWeight.bold,
          color: AppColors.white,
        ),
      ),
    );
  }
}
