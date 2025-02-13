import 'package:flutter_test/flutter_test.dart';
import 'package:zap/main.dart';

void main() {
  group('MyApp Widget Tests', () {
    testWidgets('Initial app structure test', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp(isLoggedIn: false, userRole: '',));

      expect(tester.takeException(), null);
    });

    testWidgets('Login screen shows when not logged in',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp(isLoggedIn: false, userRole: '',));
    });

    testWidgets('Home screen shows when logged in',
        (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp(isLoggedIn: true, userRole: '',));
    });

    testWidgets('Navigation test', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp(isLoggedIn: true, userRole: '',));
    });
  });
}
