import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salonhub_v2/app/widgets/payment_method_logo.dart';

void main() {
  testWidgets('logo ShopeePay, DANA, dan COD bisa dirender', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              PaymentMethodLogo(name: 'ShopeePay'),
              PaymentMethodLogo(name: 'DANA'),
              PaymentMethodLogo(name: 'COD'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('COD'), findsOneWidget);
  });
}
