import 'package:compare/screens/login_screen.dart';
import 'package:compare/screens/splash_screen.dart';
import 'package:compare/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('SplashScreen shows LoginScreen after 1000ms', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));

    expect(find.byKey(const ValueKey('splash_screen')), findsOneWidget);
    expect(find.text('Log in with Google'), findsNothing);

    final Rect logoRect = tester.getRect(
      find.byKey(const ValueKey('splash_logo_card')),
    );
    expect(logoRect.left, closeTo(154, 0.5));
    expect(logoRect.top, closeTo(343, 0.5));
    expect(logoRect.width, closeTo(94, 0.5));
    expect(logoRect.height, closeTo(94, 0.5));

    await tester.pump(const Duration(milliseconds: 999));
    expect(find.byKey(const ValueKey('splash_screen')), findsOneWidget);
    expect(find.text('Log in with Google'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    expect(find.byKey(const ValueKey('splash_screen')), findsNothing);
    expect(find.text('Log in with Google'), findsOneWidget);
  });

  testWidgets('LoginScreen continues to the home page after login', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    expect(find.text('Log in with Google'), findsOneWidget);
    await tester.tap(find.text('Log in with Google'));
    await tester.pumpAndSettle();

    expect(find.text('ONE CRAVING.\nTHREE PRICES.'), findsOneWidget);
  });

  testWidgets('LoginScreen matches Figma layout geometry and interactions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    bool signUpTapped = false;
    bool logInTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onSignUpWithGoogle: () => signUpTapped = true,
          onLogInWithGoogle: () => logInTapped = true,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Sign up with Google'), findsOneWidget);
    expect(find.text('Log in with Google'), findsOneWidget);

    final Rect cardRect = tester.getRect(
      find.byKey(const ValueKey('brand_logo_card')),
    );
    expect(cardRect.left, closeTo(154, 0.5));
    expect(cardRect.top, closeTo(260, 0.5));
    expect(cardRect.width, closeTo(94, 0.5));
    expect(cardRect.height, closeTo(94, 0.5));

    final Rect signUpRect = tester.getRect(
      find.byKey(const ValueKey('sign_up_google_button')),
    );
    expect(signUpRect.left, closeTo(53, 0.5));
    expect(signUpRect.width, closeTo(296, 0.5));
    expect(signUpRect.height, closeTo(56, 0.5));
    expect(874 - signUpRect.bottom, closeTo(156, 0.5));

    final Rect logInRect = tester.getRect(
      find.byKey(const ValueKey('log_in_google_button')),
    );
    expect(logInRect.left, closeTo(24, 0.5));
    expect(logInRect.width, closeTo(354, 0.5));
    expect(logInRect.height, closeTo(56, 0.5));
    expect(874 - logInRect.bottom, closeTo(78, 0.5));

    await tester.tap(find.text('Sign up with Google'));
    await tester.pump();
    expect(signUpTapped, isTrue);

    await tester.tap(find.text('Log in with Google'));
    await tester.pump();
    expect(logInTapped, isTrue);
  });

  testWidgets('Compare home page filters dish recommendations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: CompareHomeScreen()));
    expect(find.text('Compare'), findsOneWidget);
    expect(find.text('ONE CRAVING.\nTHREE PRICES.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'pizza');
    await tester.pump();
    await tester.dragUntilVisible(
      find.text('Worth a bite'),
      find.byType(CustomScrollView),
      const Offset(0, -300),
    );

    expect(find.text('Margherita pizza'), findsOneWidget);
    expect(find.text('Paneer tikka bowl'), findsNothing);
  });

  testWidgets('Compare navigation matches the icon-only Figma navbar', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: CompareHomeScreen()));

    for (final label in ['Home', 'Compare', 'Offers', 'Orders', 'You']) {
      final destination = find.byKey(ValueKey('bottom_nav_$label'));
      expect(destination, findsOneWidget);
      expect(tester.getSemantics(destination).label, label);
      expect(
        find.descendant(of: destination, matching: find.text(label)),
        findsNothing,
      );
    }

    final home = find.byKey(const ValueKey('bottom_nav_Home'));
    expect(
      tester.getSemantics(home).flagsCollection.isSelected.toString(),
      'Tristate.isTrue',
    );

    await tester.tap(find.byKey(const ValueKey('bottom_nav_Compare')));
    await tester.pump();
    final compare = find.byKey(const ValueKey('bottom_nav_Compare'));
    expect(
      tester.getSemantics(compare).flagsCollection.isSelected.toString(),
      'Tristate.isTrue',
    );
    semantics.dispose();
  });
}
