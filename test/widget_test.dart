
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application/main.dart';

void main() {
  testWidgets(
    'Aplikasi Data Dosen TRPL berhasil dibuka',
    (WidgetTester tester) async {
      await tester.pumpWidget(const DosenApp());

      expect(
        find.text('Data Dosen TRPL'),
        findsOneWidget,
      );
    },
  );
}