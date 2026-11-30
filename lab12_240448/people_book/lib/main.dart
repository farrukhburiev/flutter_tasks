import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final favourites = await FavouritesDb.open();
  runApp(
    PeopleBookApp(settings: SettingsStore(prefs), favourites: favourites),
  );
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favourites,
  });

  final SettingsStore settings;
  final FavouritesDb favourites;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SettingsStore>.value(value: settings),
        RepositoryProvider<FavouritesDb>.value(value: favourites),
        RepositoryProvider<PeopleApi>(create: (_) => PeopleApi()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<SettingsCubit>(create: (_) => SettingsCubit(settings)),
          BlocProvider<PeopleCubit>(
            create: (context) =>
                PeopleCubit(context.read<PeopleApi>(), settings)..load(),
          ),
          BlocProvider<FavouritesCubit>(
            create: (_) => FavouritesCubit(favourites)..load(),
          ),
        ],
        child: BlocBuilder<SettingsCubit, Settings>(
          buildWhen: (previous, current) =>
              previous.darkMode != current.darkMode,
          builder: (context, state) => MaterialApp(
            title: 'People Book',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.indigo),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.indigo,
              brightness: Brightness.dark,
            ),
            themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    );
  }
}
