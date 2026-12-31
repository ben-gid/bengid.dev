// Startup file for the build in app/. To rebuild: copy to lib/ in Baker-s-Calculator, then
// flutter build web --release -t lib/main_web.dart --base-href /bakers-calculator/app/   (canvaskit/ is loaded from Google, so leave it out)
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/notification_service.dart';
import 'data/recipe_repository.dart';
import 'data/settings_repository.dart';
import 'domain/models/saved_recipe.dart';
import 'state/providers.dart';

/// The browser demo on bengid.dev. A browser has no documents folder, so recipes last until the page closes.
class MemoryRecipeRepository implements RecipeRepository {
  List<SavedRecipe> _recipes = [];
  @override
  Future<List<SavedRecipe>> load() async => _recipes;
  @override
  Future<void> save(List<SavedRecipe> recipes) async => _recipes = [...recipes];
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(preferences)),
        recipeRepositoryProvider.overrideWithValue(MemoryRecipeRepository()),
        notificationServiceProvider.overrideWithValue(NotificationService()),
      ],
      child: const BakersCalculatorApp(),
    ),
  );
}
