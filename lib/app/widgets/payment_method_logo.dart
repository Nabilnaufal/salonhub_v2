import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salonhub_v2/app/constant/theme.dart';

/// Logo metode pembayaran: SVG resmi untuk ShopeePay/DANA, badge untuk COD.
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

  static const _logos = <String, String>{
    'SHOPEEPAY': 'lib/assets/icons/ShopeePay Logo - Colored - zonalogo.com.svg',
    'DANA': 'lib/assets/icons/Dana Logo - Colored - zonalogo.com.svg',
  };

  @override
  Widget build(BuildContext context) {
    final logo = _logos[name.toUpperCase()];
    if (logo != null) {
      return SizedBox(
        width: width,
        height: height,
        child: SvgPicture.asset(logo, fit: BoxFit.contain),
      );
    }

    // COD tidak punya logo brand.
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF15803D),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'COD',
        style: AppTextStyles.caption2.copyWith(
          color: AppColors.white,
          fontSize: 13,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
