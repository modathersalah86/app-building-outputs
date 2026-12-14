import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_054/data/recipe_store.dart';
import 'package:bound_b200_054/main.dart';

void main() {
  testWidgets('recipe box shows the seeded recipe list', (tester) async {
    await tester.pumpWidget(RecipeBoxApp(store: RecipeStore()));

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
    expect(find.text('New recipe'), findsOneWidget);
  });
}
