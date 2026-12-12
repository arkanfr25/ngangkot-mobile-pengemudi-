import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ngangkot_mobile_pengemudi/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Ngangkot app dapat dibuka', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const NgangkotApp());

    await tester.pumpAndSettle();

    expect(find.text('Ngangkot'), findsOneWidget);
  });
}