import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salonhub_v2/app/constant/theme.dart';

/// Logo metode pembayaran: badge warna untuk brand e-wallet, SVG untuk lainnya.
class PaymentMethodLogo extends StatelessWidget {
  const PaymentMethodLogo({
    super.key,
    required this.name,
    this.image,
    this.width = 58,
    this.height = 36,
  });

  final String name;
  final String? image;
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
    if (brand == null) {
      return image == null
          ? const SizedBox.shrink()
          : SvgPicture.asset(image!, fit: BoxFit.contain);
    }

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
