class ApiConstants {
  ApiConstants._();

  static const String mealDbBaseUrl = 'https://www.themealdb.com/api/json/v1/1';

  static String searchMeals(String query) => '$mealDbBaseUrl/search.php?s=$query';
  static String getCategories() => '$mealDbBaseUrl/categories.php';
  static String getMealById(String id) => '$mealDbBaseUrl/lookup.php?i=$id';
  static String getRandomMeal() => '$mealDbBaseUrl/random.php';
  static String filterByCategory(String category) => '$mealDbBaseUrl/filter.php?c=$category';
}
