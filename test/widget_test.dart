import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:robocare/app/app.dart';
import 'package:robocare/app/routes.dart';
import 'package:robocare/screens/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash screen shows the RoboCare logo then opens home',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ProviderScope(child: RoboCareApp()));

    // Splash is shown first with the brand wordmark.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('RoboCare'), findsOneWidget);

    // After the splash delay the home dashboard appears.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byType(SplashScreen), findsNothing);
    expect(find.text('Start Cleaning'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('RoboCare home renders and connects to mock robot',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(child: RoboCareApp(initialRoute: AppRoutes.home)),
    );
    await tester.pump(const Duration(milliseconds: 800));

    expect(find.text('RoboCare'), findsOneWidget);
    expect(find.text('Start Cleaning'), findsOneWidget);
    expect(find.text('Deep Cleaning'), findsOneWidget);
    expect(find.text('Robot Status'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('EMERGENCY STOP'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('EMERGENCY STOP'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Start Cleaning transitions to cleaning state', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      const ProviderScope(child: RoboCareApp(initialRoute: AppRoutes.home)),
    );
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(find.text('Start Cleaning'));
    await tester.pump(const Duration(milliseconds: 400));

    // Stop becomes available while cleaning.
    expect(find.text('Stop'), findsOneWidget);

    // Let the simulated cleaning sequence finish so no timers remain.
    await tester.pump(const Duration(seconds: 16));
    await tester.pumpWidget(const SizedBox());
  });
}
