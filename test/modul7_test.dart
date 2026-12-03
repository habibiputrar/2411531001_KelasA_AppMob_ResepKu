import 'package:resepku/services/auth_service.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:resepku/services/recipe_service.dart';

import 'package:resepku/main.dart';
import 'package:resepku/pages/detail_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';

import 'package:resepku/widgets/identity_footer.dart';
import 'package:resepku/widgets/recipe_grid_card.dart';
import 'package:resepku/widgets/recipe_image.dart';
import 'package:resepku/widgets/recipe_tile.dart';

import 'recipe_fixtures.dart';

// Widget tests use Flutter's HTTP 400 stub, never the real recipe CDN.
// Successful image downloads and airplane mode still require a device test.
Future<FavoriteProvider> pumpResepKu(WidgetTester tester) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final favorites = FavoriteProvider(MemoryFavoriteStore());
  final service = RecipeService(
    client: MockClient((_) async {
      return http.Response(
        jsonEncode({
          'recipes': [
            for (final recipe in dummyRecipes)
              {
                'id': recipe.id,
                'name': recipe.name,
                'cuisine': recipe.cuisine,
                'difficulty': recipe.difficulty,
                'prepTimeMinutes': recipe.prepTimeMinutes,
                'cookTimeMinutes': recipe.cookTimeMinutes,
                'servings': recipe.servings,
                'caloriesPerServing': recipe.caloriesPerServing,
                'rating': recipe.rating,
                'image': recipe.image,
                'ingredients': recipe.ingredients,
              },
          ],
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }),
  );
  addTearDown(service.close);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AuthService>(
          create: (_) => FakeAuthService(signedInAs: 'mahasiswa@unand.ac.id'),
          dispose: (_, auth) => (auth as FakeAuthService).dispose(),
        ),
        ChangeNotifierProvider.value(value: favorites),
        Provider<RecipeService>.value(value: service),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
      ],
      child: const ResepKuApp(),
    ),
  );
  await tester.pumpAndSettle();
  return favorites;
}

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });
  testWidgets('Home registers Poppins, logo, thumbnails and identity footer', (
    tester,
  ) async {
    await pumpResepKu(tester);
    expect(
      tester.widget<ListView>(find.byType(ListView).last).semanticChildCount,
      dummyRecipes.length,
    );
    expect(find.byType(RecipeImage).evaluate().length, greaterThan(0));
    expect(find.text('$kNim • $kNama'), findsOneWidget);
    final context = tester.element(find.byType(RecipeTile).first);
    expect(Theme.of(context).textTheme.bodyMedium!.fontFamily, 'Poppins');
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/images/logo.png',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Grid favorite survives switching back to list', (tester) async {
    final favorites = await pumpResepKu(tester);
    await tester.tap(find.byTooltip('Tampilan grid'));
    await tester.pumpAndSettle();
    final grid = tester.widget<GridView>(find.byType(GridView));
    expect(
      (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
          .crossAxisCount,
      2,
    );
    expect(find.byTooltip('Tampilan list'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(RecipeGridCard).first,
        matching: find.byType(IconButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(favorites.isFavorite(dummyRecipes.first), isTrue);
    expect(tester.widget<Badge>(find.byType(Badge)).label, isA<Text>());
    expect((tester.widget<Badge>(find.byType(Badge)).label! as Text).data, '1');
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(RecipeGridCard).first,
              matching: find.byIcon(Icons.favorite),
            ),
          )
          .color,
      Colors.red,
    );
    await tester.tap(find.byTooltip('Tampilan list'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byType(RecipeTile).first,
              matching: find.byIcon(Icons.favorite),
            ),
          )
          .color,
      Colors.red,
    );
    expect(favorites.count, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Cuisine filters both modes; Alfredo opens detail with large photo',
    (tester) async {
      await pumpResepKu(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Italian'));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeTile), findsNWidgets(2));
      expect(find.text('Vegetarian Stir-Fry'), findsNothing);
      await tester.tap(find.byTooltip('Tampilan grid'));
      await tester.pumpAndSettle();
      expect(find.byType(RecipeGridCard), findsNWidgets(2));
      await tester.tap(find.text('Chicken Alfredo Pasta'));
      await tester.pumpAndSettle();
      expect(find.byType(DetailPage), findsOneWidget);
      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage),
      );
      expect(image.imageUrl, dummyRecipes[3].image);
      expect(image.placeholder, isNotNull);
      expect(image.errorWidget, isNotNull);
      expect(
        find.ancestor(
          of: find.byType(CachedNetworkImage),
          matching: find.byType(FlexibleSpaceBar),
        ),
        findsOneWidget,
      );
      final appBar = tester.widget<SliverAppBar>(find.byType(SliverAppBar));
      expect(appBar.pinned, isTrue);
      expect(appBar.expandedHeight, 260);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(FlexibleSpaceBar)).height,
        closeTo(kToolbarHeight, 0.1),
      );
      expect(find.byType(BackButton), findsOneWidget);
      expect(find.byTooltip('Tambah ke favorit'), findsOneWidget);
      expect(find.text('$kNim • $kNama'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Semua'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<GridView>(find.byType(GridView)).semanticChildCount,
        dummyRecipes.length,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Favorites have separators and stable swipe removal with SnackBar',
    (tester) async {
      final favorites = await pumpResepKu(tester);
      await favorites.toggle(dummyRecipes[0]);
      await favorites.toggle(dummyRecipes[1]);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Favorit saya'));
      await tester.pumpAndSettle();
      expect(find.byType(Divider), findsOneWidget);
      expect(find.byType(RecipeImage), findsNWidgets(2));
      expect(find.byKey(ValueKey(dummyRecipes[0].id)), findsOneWidget);
      await tester.drag(
        find.byKey(ValueKey(dummyRecipes[0].id)),
        const Offset(-400, 0),
      );
      await tester.pumpAndSettle();
      expect(favorites.count, 1);
      expect(
        find.text('${dummyRecipes[0].name} dihapus dari favorit.'),
        findsOneWidget,
      );
      expect(find.byKey(ValueKey(dummyRecipes[1].id)), findsOneWidget);
      await tester.tap(find.text('Hapus semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(favorites.count, 1);
      await tester.tap(find.text('Hapus semua'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      expect(favorites.count, 0);
      expect(find.textContaining('Belum ada resep favorit.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Settings keeps dark mode and Poppins across navigation', (
    tester,
  ) async {
    await pumpResepKu(tester);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Mode gelap'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(
        tester.element(find.widgetWithText(SwitchListTile, 'Mode gelap')),
      ).brightness,
      Brightness.dark,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    final theme = Theme.of(tester.element(find.byType(RecipeTile).first));
    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyMedium!.fontFamily, 'Poppins');
    expect(find.text('$kNim • $kNama'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Failed network image renders bundled placeholder without exception',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: SizedBox(
            width: 56,
            height: 56,
            child: RecipeImage(url: 'https://example.invalid/missing.webp'),
          ),
        ),
      );
      // Let the stubbed network request finish and decode the real asset.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/images/placeholder.png',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
