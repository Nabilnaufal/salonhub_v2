import 'dart:async';

import 'package:get/get.dart';
import 'package:salonhub_v2/app/routes/app_pages.dart';
import 'package:salonhub_v2/app/services/catalog_service.dart';
import 'package:salonhub_v2/app/services/external_actions.dart';
import 'package:salonhub_v2/app/widgets/app_snackbar.dart';

class PaymentController extends GetxController {
  final catalog = Get.find<CatalogService>();

  String methodName = 'QRIS';
  String methodImage = 'lib/assets/icons/QRIS Logo - Black - zonalogo.com.svg';
  String bookingId = '';
  int totalPrice = 0;
  String appointmentDateLabel = '';
  String serviceName = '';
  int servicePrice = 0;
  int serviceFeePrice = 25000;
  String bookingCode = '';
  String shopName = '';

  final isBusy = false.obs;
  final paymentUrl = ''.obs;

  Timer? _poll;

  @override
  void onInit() {
    _readPaymentArguments();
    super.onInit();
  }

  /// Buat invoice Doku lalu buka halaman pembayarannya di browser.
  Future<void> startPayment() async {
    if (isBusy.value) return;
    isBusy.value = true;
    try {
      final url = paymentUrl.value.isNotEmpty
          ? paymentUrl.value
          : await catalog.createDokuPayment(bookingId, method: methodName);
      paymentUrl.value = url;
      await openExternalUrl(url);
      _startPolling();
    } catch (_) {
      showAppSnack(
        'Pembayaran gagal',
        'Halaman pembayaran belum bisa dibuka. Coba lagi.',
        type: AppSnackType.error,
      );
    } finally {
      isBusy.value = false;
    }
  }

  /// Cek status ke Supabase; lunas hanya kalau webhook Doku sudah masuk.
  Future<void> checkStatus({bool silent = false}) async {
    if (bookingId.isEmpty) return;

    bool paid;
    try {
      paid = await catalog.isBookingPaid(bookingId);
    } catch (_) {
      if (!silent) {
        showAppSnack(
          'Gagal memeriksa',
          'Status pembayaran belum bisa dicek. Coba lagi.',
          type: AppSnackType.error,
        );
      }
      return;
    }

    if (paid) {
      _poll?.cancel();
      Get.offNamed(Routes.INVOICE, arguments: _invoiceArguments());
    } else if (!silent) {
      showAppSnack(
        'Belum diterima',
        'Pembayaran belum masuk. Selesaikan dulu di halaman pembayaran.',
        type: AppSnackType.info,
      );
    }
  }

  void _startPolling() {
    _poll?.cancel();
    _poll = Timer.periodic(
      const Duration(seconds: 5),
      (_) => checkStatus(silent: true),
    );
  }

  Map<String, Object?> _invoiceArguments() => {
    'appointmentDateLabel': appointmentDateLabel,
    'bookingCode': bookingCode,
    'paymentMethodName': methodName,
    'serviceName': serviceName,
    'servicePrice': servicePrice,
    'serviceFeePrice': serviceFeePrice,
    'totalPrice': totalPrice,
  };

  String formatRupiah(int amount) {
    final digits = amount.toString();
    final formatted = StringBuffer();

    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        formatted.write('.');
      }
      formatted.write(digits[index]);
    }

    return 'Rp$formatted';
  }

  void _readPaymentArguments() {
    final arguments = Get.arguments;
    if (arguments is! Map) return;

    final name = arguments['methodName'];
    if (name is String) methodName = name;

    final image = arguments['methodImage'];
    if (image is String) methodImage = image;

    final id = arguments['bookingId'];
    if (id is String) bookingId = id;

    final code = arguments['bookingCode'];
    if (code is String) bookingCode = code;

    final shop = arguments['shopName'];
    if (shop is String) shopName = shop;

    final total = arguments['totalPrice'];
    if (total is int) totalPrice = total;

    final dateLabel = arguments['appointmentDateLabel'];
    if (dateLabel is String) appointmentDateLabel = dateLabel;

    final selectedServiceName = arguments['serviceName'];
    if (selectedServiceName is String) serviceName = selectedServiceName;

    final selectedServicePrice = arguments['servicePrice'];
    if (selectedServicePrice is int) servicePrice = selectedServicePrice;

    final feePrice = arguments['serviceFeePrice'];
    if (feePrice is int) serviceFeePrice = feePrice;
  }

  @override
  void onClose() {
    _poll?.cancel();
    super.onClose();
  }
}
