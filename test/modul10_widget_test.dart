import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:resepku/main.dart';
import 'package:resepku/pages/detail_page.dart';
import 'package:resepku/pages/home_page.dart';
import 'package:resepku/providers/favorite_provider.dart';
import 'package:resepku/providers/settings_provider.dart';
import 'package:resepku/services/auth_service.dart';
import 'package:resepku/services/recipe_service.dart';
import 'package:resepku/widgets/recipe_hero.dart';
import 'package:resepku/widgets/recipe_grid_card.dart';
import 'package:resepku/widgets/recipe_tile.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';
import 'recipe_fixtures.dart';

Future<({FavoriteProvider favorites, SettingsProvider settings})> launch(
  WidgetTester tester,
  FakeAuthService auth, {
  MemoryFavoriteStore? store,
}) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final settings = SettingsProvider();
  final favorites = FavoriteProvider(store ?? MemoryFavoriteStore());
  await settings.load();
  await favorites.load();
  final service = RecipeService(
    client: MockClient(
      (_) async => http.Response(
        jsonEncode({
          'recipes': dummyRecipes.take(3).map((r) => r.toJson()).toList(),
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      ),
    ),
  );
  addTearDown(service.close);
  addTearDown(auth.dispose);
  addTearDown(settings.dispose);
  addTearDown(favorites.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(value: auth),
        Provider<RecipeService>.value(value: service),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: const ResepKuApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (favorites: favorites, settings: settings);
}

Future<void> credentials(WidgetTester tester, String password) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Email'),
    '  mahasiswa@unand.ac.id  ',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    password,
  );
}

Future<void> doubleTapPhoto(WidgetTester tester) async {
  final position = tester.getCenter(find.byKey(const ValueKey('detail-photo')));
  await tester.tapAt(position);
  await tester.pump(const Duration(milliseconds: 80));
  await tester.tapAt(position);
  await tester.pump();
}

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  testWidgets('Signed out shows login; wrong password stays on login', (
    tester,
  ) async {
    await launch(tester, FakeAuthService());
    expect(find.text('Masuk ke ResepKu'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    await credentials(tester, 'salah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.byType(RecipeTile), findsNothing);
  });

  testWidgets('Login trims email and logout removes Settings route', (
    tester,
  ) async {
    final auth = FakeAuthService();
    final state = await launch(tester, auth);
    await credentials(tester, 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.byType(RecipeTile), findsNWidgets(3));
    expect(auth.currentEmail, 'mahasiswa@unand.ac.id');
    await state.settings.setDark(true);
    await tester.pumpAndSettle();
    expect(auth.streamCalls, 1);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('mahasiswa@unand.ac.id'), findsOneWidget);
    await tester.ensureVisible(find.text('Keluar'));
    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke ResepKu'), findsOneWidget);
    expect(find.text('Pengaturan'), findsNothing);
    expect(find.byType(BackButton), findsNothing);
    expect(auth.currentEmail, isNull);
  });

  testWidgets('Registration validates minimum password and signs in', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await launch(tester, auth);
    await tester.tap(find.text('Belum punya akun? Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Lupa password?'), findsNothing);
    await credentials(tester, '123');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
    expect(auth.currentEmail, isNull);
    await credentials(tester, 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('Reset requires valid email but does not require password', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await launch(tester, auth);
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'x @example.com',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.text('Format email tidak valid'), findsOneWidget);
    expect(auth.lastResetEmail, isNull);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      ' mahasiswa@unand.ac.id ',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(auth.lastResetEmail, 'mahasiswa@unand.ac.id');
    expect(
      find.text('Jika email terdaftar, tautan reset sudah dikirim.'),
      findsOneWidget,
    );
  });

  testWidgets('Reset failure shows error without a success notification', (
    tester,
  ) async {
    final auth = FakeAuthService()
      ..failure = AuthException('Tidak ada koneksi internet.');
    await launch(tester, auth);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'mahasiswa@unand.ac.id',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
    expect(
      find.text('Jika email terdaftar, tautan reset sudah dikirim.'),
      findsNothing,
    );
  });

  testWidgets('Hero tags match detail and list/grid favorite icons animate', (
    tester,
  ) async {
    final auth = FakeAuthService(signedInAs: 'mahasiswa@unand.ac.id');
    final state = await launch(tester, auth);
    final tags = tester
        .widgetList<Hero>(find.byType(Hero))
        .map((h) => h.tag)
        .toList();
    expect(tags.toSet().length, tags.length);
    expect(tags, contains(RecipeHero.tagFor(dummyRecipes.first.id)));
    expect(
      find.descendant(
        of: find.byType(RecipeTile),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.byTooltip('Tambah ke favorit').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ScaleTransition), findsWidgets);
    await tester.pumpAndSettle();
    expect(state.favorites.count, 1);
    await tester.tap(find.text(dummyRecipes.first.name));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    expect(
      tester
          .widget<Hero>(
            find.descendant(
              of: find.byType(DetailPage),
              matching: find.byType(Hero),
            ),
          )
          .tag,
      RecipeHero.tagFor(dummyRecipes.first.id),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Tampilan grid'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(RecipeGridCard),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.text(dummyRecipes.first.name));
    await tester.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Double tap adds once, animates and never removes favorite', (
    tester,
  ) async {
    final state = await launch(
      tester,
      FakeAuthService(signedInAs: 'mahasiswa@unand.ac.id'),
    );
    await tester.tap(find.text(dummyRecipes.first.name));
    await tester.pumpAndSettle();
    await doubleTapPhoto(tester);
    await tester.pump(const Duration(milliseconds: 100));
    expect(state.favorites.count, 1);
    final scale = tester
        .widgetList<ScaleTransition>(find.byType(ScaleTransition))
        .where((w) => w.child is Icon && (w.child as Icon).size == 96)
        .single;
    expect(scale.scale.value, greaterThan(0));
    await tester.pumpAndSettle();
    await doubleTapPhoto(tester);
    await tester.pumpAndSettle();
    expect(state.favorites.count, 1);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Failed storage during double tap does not add favorite', (
    tester,
  ) async {
    final store = MemoryFavoriteStore()..failWrites = true;
    final state = await launch(
      tester,
      FakeAuthService(signedInAs: 'mahasiswa@unand.ac.id'),
      store: store,
    );
    await tester.tap(find.text(dummyRecipes.first.name));
    await tester.pumpAndSettle();
    await doubleTapPhoto(tester);
    await tester.pumpAndSettle();
    expect(state.favorites.count, 0);
    expect(find.textContaining('Gagal menyimpan perubahan'), findsOneWidget);
  });
}
