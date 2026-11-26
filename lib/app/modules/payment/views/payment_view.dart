import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:salonhub_v2/app/constant/theme.dart';
import 'package:salonhub_v2/app/widgets/app_primary_button.dart';
import 'package:salonhub_v2/app/widgets/payment_method_logo.dart';

import '../controllers/payment_controller.dart';

class PaymentView extends GetView<PaymentController> {
  const PaymentView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.coolGray100,
      body: SafeArea(
        left: false,
        right: false,
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    _buildWaitingAnimation(),
                    const SizedBox(height: 6),
                    Text(
                      'Menunggu pembayaran',
                      style: AppTextStyles.headline4.copyWith(
                        color: AppColors.blueGray900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Selesaikan pembayaran di halaman Doku. Status pesanan '
                      'diperbarui otomatis setelah pembayaran diterima.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.body3.copyWith(
                        color: AppColors.blueGray500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPaymentCard(),
                    const SizedBox(height: 18),
                    _buildTotalCard(),
                    const SizedBox(height: 20),
                    _buildPaidButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 62,
      color: AppColors.blueGray50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: Get.back,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 40),
            icon: const Icon(Icons.arrow_back, color: AppColors.blueGray900),
          ),
          const SizedBox(width: 10),
          Text(
            'Pembayaran',
            style: AppTextStyles.headline4.copyWith(
              color: AppColors.blueGray900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaitingAnimation() {
    return SizedBox(
      width: double.infinity,
      height: 170,
      child: Lottie.asset(
        'lib/assets/lottie/Waiting.json',
        width: 150,
        height: 150,
        repeat: true,
        delegates: LottieDelegates(
          values: [
            ValueDelegate.color(const [
              '**',
              'Fill 1',
            ], value: AppColors.primary900),
            ValueDelegate.color(const [
              'Bulet',
              'Ellipse 1',
              'Stroke 1',
            ], value: AppColors.primary700),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentCard() {
    return _paymentCard(
      children: [
        Container(
          height: 58,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.blueGray50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: PaymentMethodLogo(
            name: controller.methodName,
            width: 96,
            height: 40,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Pembayaran lewat ${controller.methodName}',
          style: AppTextStyles.headline5.copyWith(color: AppColors.blueGray900),
        ),
        const SizedBox(height: 8),
        Text(
          'Kamu akan diarahkan ke halaman pembayaran Doku yang aman untuk '
          'menyelesaikan transaksi.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption1.copyWith(color: AppColors.blueGray500),
        ),
        const SizedBox(height: 14),
        Obx(
          () => SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton(
              onPressed: controller.isBusy.value
                  ? null
                  : controller.startPayment,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary900,
                side: const BorderSide(color: AppColors.primary900),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                controller.paymentUrl.value.isEmpty
                    ? 'Buka halaman pembayaran'
                    : 'Buka lagi halaman pembayaran',
                style: AppTextStyles.caption1.copyWith(
                  color: AppColors.primary900,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _paymentCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.blueGray200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTotalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Total pembayaran',
              style: AppTextStyles.body3.copyWith(
                color: AppColors.blueGray900,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            controller.formatRupiah(controller.totalPrice),
            style: AppTextStyles.headline5.copyWith(
              color: AppColors.primary900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaidButton() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        height: 48,
        child: IgnorePointer(
          ignoring: controller.isBusy.value,
          child: FilledButton(
            onPressed: controller.isBusy.value
                ? null
                : () {
                    if (controller.paymentUrl.value.isEmpty) {
                      controller.startPayment();
                    } else {
                      controller.checkStatus();
                    }
                  },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary900,
              foregroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            child: controller.isBusy.value
                ? const AppButtonSpinner()
                : Text(
                    controller.paymentUrl.value.isEmpty
                        ? 'Lanjut ke pembayaran'
                        : 'Cek status pembayaran',
                    style: AppTextStyles.headline5.copyWith(
                      color: AppColors.white,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
