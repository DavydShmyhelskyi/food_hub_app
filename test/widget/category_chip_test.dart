import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/home/presentation/widgets/category_chip.dart';

void main() {
  Widget buildChip({
    String label = 'Chicken',
    bool selected = false,
    VoidCallback? onTap,
  }) =>
      MaterialApp(
        home: Scaffold(
          body: CategoryChip(
            label: label,
            selected: selected,
            onTap: onTap ?? () {},
          ),
        ),
      );

  testWidgets('CategoryChip renders label', (tester) async {
    await tester.pumpWidget(buildChip(label: 'Beef'));
    expect(find.text('Beef'), findsOneWidget);
  });

  testWidgets('CategoryChip shows as selected FilterChip', (tester) async {
    await tester.pumpWidget(buildChip(selected: true));
    final chip = tester.widget<FilterChip>(find.byType(FilterChip));
    expect(chip.selected, isTrue);
  });

  testWidgets('CategoryChip calls onTap when tapped', (tester) async {
    var tapped = false;
    await tester.pumpWidget(buildChip(onTap: () => tapped = true));
    await tester.tap(find.byType(FilterChip));
    expect(tapped, isTrue);
  });

  testWidgets('CategoryChip unselected by default', (tester) async {
    await tester.pumpWidget(buildChip());
    final chip = tester.widget<FilterChip>(find.byType(FilterChip));
    expect(chip.selected, isFalse);
  });
}
