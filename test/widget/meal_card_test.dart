import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/home/domain/meal_model.dart';
import 'package:food_hub_app/features/home/presentation/widgets/meal_card.dart';

void main() {
  const testMeal = MealModel(
    id: '1',
    name: 'Pasta Carbonara',
    category: 'Pasta',
    area: 'Italian',
    thumbnailUrl: null,
  );

  Widget buildCard({
    VoidCallback? onTap,
    bool isFavorite = false,
    VoidCallback? onFavoriteToggled,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 320,
            child: MealCard(
              meal: testMeal,
              onTap: onTap ?? () {},
              isFavorite: isFavorite,
              onFavoriteToggled: onFavoriteToggled,
            ),
          ),
        ),
      );

  testWidgets('MealCard displays meal name as image overlay', (tester) async {
    await tester.pumpWidget(buildCard());
    expect(find.text('Pasta Carbonara'), findsOneWidget);
  });

  testWidgets('MealCard displays area in meta row', (tester) async {
    await tester.pumpWidget(buildCard());
    expect(find.text('Italian'), findsOneWidget);
  });

  testWidgets('MealCard displays category chip', (tester) async {
    await tester.pumpWidget(buildCard());
    expect(find.text('Pasta'), findsOneWidget);
  });

  testWidgets('MealCard calls onTap when card tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(buildCard(onTap: () => tapped = true));
    await tester.tap(find.byType(InkWell).first);
    expect(tapped, isTrue);
  });

  testWidgets('MealCard shows placeholder icon when no thumbnail', (tester) async {
    await tester.pumpWidget(buildCard());
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });

  testWidgets('MealCard shows heart button when onFavoriteToggled provided', (tester) async {
    await tester.pumpWidget(buildCard(onFavoriteToggled: () {}));
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('MealCard shows filled heart when isFavorite = true', (tester) async {
    await tester.pumpWidget(buildCard(isFavorite: true, onFavoriteToggled: () {}));
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('MealCard heart button triggers onFavoriteToggled', (tester) async {
    var toggled = false;
    await tester.pumpWidget(buildCard(onFavoriteToggled: () => toggled = true));
    await tester.tap(find.byIcon(Icons.favorite_border));
    expect(toggled, isTrue);
  });
}
