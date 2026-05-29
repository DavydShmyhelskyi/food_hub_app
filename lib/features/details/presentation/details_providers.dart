import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/details_repository_impl.dart';
import '../domain/details_repository.dart';
import '../domain/meal_details_model.dart';

final detailsRepositoryProvider = Provider<DetailsRepository>(
  (_) => DetailsRepositoryImpl(),
);

final mealDetailsProvider =
    AsyncNotifierProviderFamily<MealDetailsNotifier, MealDetailsModel?, String>(
  MealDetailsNotifier.new,
);

class MealDetailsNotifier
    extends FamilyAsyncNotifier<MealDetailsModel?, String> {
  @override
  Future<MealDetailsModel?> build(String arg) =>
      ref.watch(detailsRepositoryProvider).getMealById(arg);
}
