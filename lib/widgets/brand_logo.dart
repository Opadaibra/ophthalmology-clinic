import 'package:flutter/material.dart';
import '../core/constants/app_config.dart';

/// قصّ هادئ لشعار البطاقة، بدون وميض أو حركة مستمرة.
class BrandLogo extends StatelessWidget {
  final double size;

  const BrandLogo({
    super.key,
    this.size = 64,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFC6A35A), width: 1.2),
      ),
      child: ClipOval(
        child: FittedBox(
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.7),
          child: Image.asset(
            AppConfig.brandCardAsset,
            width: size * 2.4,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
