import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:bloc_notes/main.dart';

void main() {
  testWidgets('BlocNotesApp démarre sans erreur', (WidgetTester tester) async {
    // Initialiser SharedPreferences avec des données vides pour le test
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(BlocNotesApp(prefs: prefs));
    await tester.pump();

    // Vérifier que l'appBar "Mes Notes" est affiché
    expect(find.text('Mes Notes'), findsOneWidget);
  });
}
