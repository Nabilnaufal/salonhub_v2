import 'package:flutter/material.dart';
import 'package:salonhub_v2/app/constant/theme.dart';

/// Badge warna metode pembayaran (ShopeePay, DANA, COD).
class PaymentMethodLogo extends StatelessWidget {
  const PaymentMethodLogo({
    super.key,
    required this.name,
    this.width = 58,
    this.height = 36,
  });

  final String name;
  final double width;
  final double height;

  static const _brands = <String, (Color, String)>{
    'SHOPEEPAY': (Color(0xFFEE4D2D), 'SPay'),
    'DANA': (Color(0xFF118EEA), 'DANA'),
    'COD': (Color(0xFF15803D), 'COD'),
  };

  @override
  Widget build(BuildContext context) {
    final brand = _brands[name.toUpperCase()];
    if (brand == null) return SizedBox(width: width, height: height);

    final (color, label) = brand;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: AppTextStyles.caption2.copyWith(
          color: AppColors.white,
          fontSize: label.length > 3 ? 11 : 13,
          fontWeight: FontWeight.w800,
          letterSpacing: .2,
        ),
      ),
    );
  }
}
