import 'package:material_ui/material_ui.dart';

class GreenAttendanceCircle extends StatelessWidget {
  final double percentage;
  final double size;

  const GreenAttendanceCircle({
    super.key,
    required this.percentage,
    this.size = 68,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = (percentage / 100.0).clamp(0.0, 1.0);
    final ringColor = percentage >= 75.0
        ? Colors.green.shade600
        : Colors.green.shade400;
    final trackColor = Colors.green.withValues(alpha: 0.16);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clamped,
              strokeWidth: 6,
              backgroundColor: trackColor,
              valueColor: AlwaysStoppedAnimation<Color>(ringColor),
            ),
          ),
          Text(
            '${percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: size * 0.22,
              color: ringColor,
            ),
          ),
        ],
      ),
    );
  }
}
