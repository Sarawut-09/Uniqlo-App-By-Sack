import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// โลโก้ข้อความของแบรนด์ SACKWEAR (กล่องสี่เหลี่ยมสีแดงสไตล์มินิมอล)
class BrandLogo extends StatelessWidget {
  final bool showWordmark;
  final double boxSize;

  const BrandLogo({
    super.key,
    this.showWordmark = true,
    this.boxSize = 34,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: boxSize,
          height: boxSize,
          color: AppTheme.primaryRed,
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: Text(
                'SACK\nWEAR',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.white,
                  fontSize: boxSize * 0.27,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(width: 10),
          const Text(
            'SACKWEAR',
            style: TextStyle(
              color: AppTheme.black,
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ],
      ],
    );
  }
}
