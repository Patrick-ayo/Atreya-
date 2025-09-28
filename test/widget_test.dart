import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:patient_ui/main.dart';

void main() {
  testWidgets('App boots and shows branding', (WidgetTester tester) async {
    await tester.pumpWidget(const AyurvedaHospitalApp());

    // Verify that the initial authentication screen branding is present
    expect(find.text('Ayurveda Health'), findsOneWidget);
    expect(find.byIcon(Icons.local_hospital), findsWidgets);
  });
}
