import 'package:flutter_test/flutter_test.dart';
import 'package:car_care_diagnostic/main.dart';

void main() {
  testWidgets("L'application démarre", (WidgetTester tester) async {
    await tester.pumpWidget(const CarCareApp());
  });
}