import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/catalogue_cache.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_repository.dart';
import 'features/catalogue/catalogue_screen.dart';
import 'features/catalogue/fake_catalogue_repository.dart';
import 'features/catalogue/http_catalogue_repository.dart';
import 'features/settings/settings_model.dart';
import 'features/shelf/fake_shelf_repository.dart';
import 'features/shelf/http_shelf_repository.dart';
import 'features/shelf/shelf_model.dart';
import 'features/shelf/shelf_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = SharedPreferencesAsync();
  final dark = await prefs.getBool('darkMode') ?? false;
  final query = await prefs.getString('bookie_default_query') ?? 'fiction';
  final photo = await prefs.getString('bookie_photo');
  const store = SecureStore();
  final token = await store.readToken();
  final catalogueApi = Env.useFakes
      ? null
      : ApiClient.live(host: Env.host, store: store);
  final shelfApi = Env.useFakes
      ? null
      : ApiClient.live(host: Env.shelfHost, store: store, authenticated: true);
  final CatalogueRepository catalogue = catalogueApi == null
      ? FakeCatalogueRepository()
      : HttpCatalogueRepository(catalogueApi, CatalogueCache());
  final ShelfRepository shelf = shelfApi == null
      ? FakeShelfRepository()
      : HttpShelfRepository(shelfApi);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthModel(store, token)),
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            defaultQuery: query,
            photoPath: photo,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = CatalogueModel(catalogue, query: query);
            unawaited(model.load());
            return model;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final model = ShelfModel(shelf);
            unawaited(model.load());
            return model;
          },
        ),
      ],
      child: const BookieApp(),
    ),
  );
}

class BookieApp extends StatelessWidget {
  const BookieApp({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().dark;
    final signedIn = context.watch<AuthModel>().signedIn;
    return MaterialApp(
      title: 'Bookie',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn || Env.useFakes
          ? const CatalogueScreen()
          : const LoginScreen(),
    );
  }

  ThemeData _theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFC95789),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFFFF5F8)
          : const Color(0xFF21151D),
      appBarTheme: AppBarTheme(
        backgroundColor: brightness == Brightness.light
            ? const Color(0xFFFCE3ED)
            : const Color(0xFF35212D),
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
