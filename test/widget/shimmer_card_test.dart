import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:food_hub_app/features/home/presentation/widgets/shimmer_card.dart';

void main() {
  Widget buildShimmer() => const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 300,
            height: 320,
            child: ShimmerCard(),
          ),
        ),
      );

  testWidgets('ShimmerCard renders without errors', (tester) async {
    await tester.pumpWidget(buildShimmer());
    expect(find.byType(ShimmerCard), findsOneWidget);
  });

  testWidgets('ShimmerCard contains at least one AnimatedBuilder', (tester) async {
    await tester.pumpWidget(buildShimmer());
    final shimmer = find.byType(ShimmerCard);
    expect(
      find.descendant(of: shimmer, matching: find.byType(AnimatedBuilder)),
      findsAtLeastNWidgets(1),
    );
  });

  testWidgets('ShimmerCard contains a Card', (tester) async {
    await tester.pumpWidget(buildShimmer());
    expect(
      find.descendant(of: find.byType(ShimmerCard), matching: find.byType(Card)),
      findsOneWidget,
    );
  });
}
