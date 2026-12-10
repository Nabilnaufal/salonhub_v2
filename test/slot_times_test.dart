import 'package:flutter_test/flutter_test.dart';
import 'package:salonhub_v2/app/modules/book_appointment/controllers/book_appointment_controller.dart';

void main() {
  test('slot 30 menit mengikuti jam operasional tanpa lubang', () {
    expect(timeSlotsBetween('09:00:00', '12:00:00'), [
      '09.00',
      '09.30',
      '10.00',
      '10.30',
      '11.00',
      '11.30',
    ]);
  });

  test('slot terakhir minimal 30 menit sebelum tutup', () {
    expect(timeSlotsBetween('08:00:00', '17:15:00').last, '16.30');
  });

  test('kosong bila toko tutup atau jam tidak valid', () {
    expect(timeSlotsBetween(null, '17:00:00'), isEmpty);
    expect(timeSlotsBetween('10:00:00', '10:00:00'), isEmpty);
    expect(timeSlotsBetween('18:00:00', '09:00:00'), isEmpty);
  });
}
