import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/auth/auth_model.dart';
import 'features/catalogue/catalogue_cache.dart';
import 'features/catalogue/catalogue_model.dart';
import 'features/catalogue/catalogue_repository.dart';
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
  final dark = await prefs.getBool(SettingsModel.darkKey) ?? false;
  final filter = SettingsModel.parseFilter(
    await prefs.getString(SettingsModel.filterKey),
  );
  final avatar = await prefs.getString(SettingsModel.avatarKey);

  const store = SecureStore();

  if (await prefs.getBool('installed') == null) {
    await store.clear();
    await prefs.setBool('installed', true);
  }
  final token = await store.readToken();

  final CatalogueRepository catalogue;
  final ShelfRepository shelf;
  if (Env.useFakes) {
    catalogue = FakeCatalogueRepository(
      delay: const Duration(milliseconds: 400),
    );
    shelf = FakeShelfRepository(delay: const Duration(milliseconds: 400));
  } else {
    final client = Client();
    catalogue = HttpCatalogueRepository(
      ApiClient(client, host: Env.catalogueHost),
      CatalogueCache(),
    );
    shelf = HttpShelfRepository(
      ApiClient(client, host: Env.shelfHost, store: store),
      path: Env.shelfPath,
    );
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsModel(
            prefs,
            dark: dark,
            defaultFilter: filter,
            avatarPath: avatar,
          ),
        ),
        ChangeNotifierProvider(create: (_) => AuthModel(store, token: token)),
        Provider<CatalogueRepository>.value(value: catalogue),
        ChangeNotifierProvider(create: (_) => CatalogueModel(catalogue)),
        ChangeNotifierProvider(
          create: (_) => ShelfModel(shelf, filter: filter),
        ),
      ],
      child: const App(),
    ),
  );
}
