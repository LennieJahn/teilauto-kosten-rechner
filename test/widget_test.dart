import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teilauto_rechner/main.dart';

void main() {
  testWidgets('Strecke und Dauer aktualisieren beide Vergleiche sofort', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());
    await tester.pumpAndSettle();
    expect(find.text('teilAuto Rechner'), findsOneWidget);
    expect(find.text('Transporter'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '20');
    await tester.pump();
    expect(find.text(money(664)), findsOneWidget);
    expect(find.text(money(760)), findsOneWidget);
    expect(find.text(money(600)), findsOneWidget);
    expect(find.text(money(1340)), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<int>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('4').last);
    await tester.pumpAndSettle();
    expect(find.text(money(1216)), findsOneWidget);
    expect(find.text(money(760)), findsOneWidget);
    expect(find.text(money(600)), findsOneWidget);
    expect(find.text(money(1340)), findsOneWidget);
    expect(
      find.text(
        'Ein Mini ist ${money(124)} günstiger als zwei Cityflitzer-Fahrten.',
      ),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '8,73');
    await tester.pump();
    expect(find.text('Beide Varianten kosten gleich viel.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '0');
    await tester.pump();
    expect(
      find.text('Cityflitzer ist ${money(96)} günstiger als ein Mini.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '1,');
    await tester.pump();
    expect(find.text(money(1340)), findsNothing);
    expect(find.text(money(760)), findsNothing);
    expect(find.textContaining('Bitte 0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    expect(find.textContaining('günstiger'), findsNothing);
  });
  testWidgets('Kleines Smartphone im Dunkelmodus', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const CalculatorApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '999999999,999');
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );
  });
}
