import '/core/imports/common_imports.dart';

class PrimaryText extends StatelessWidget {
  final String text;
  final double? fontSize;
  final double? heightText;
  final double? letterSpacing;
  final Color? color;
  final FontWeight? fontWeight;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const PrimaryText(
    this.text, {
    super.key,
    this.fontSize,
    this.color,
    this.fontWeight,
    this.textAlign,
    this.heightText,
    this.letterSpacing,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      style: TextStyle(
        fontSize: fontSize ?? 14.sp,
        color: color ?? AppColors.black,
        height: heightText,
        letterSpacing: letterSpacing ?? -0.5,
        fontWeight: fontWeight ?? FontWeight.normal,
      ),
    );
  }
}
