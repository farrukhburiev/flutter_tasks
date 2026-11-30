import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';

class Settings {
  const Settings({
    required this.darkMode,
    required this.pageSize,
    required this.nationalities,
  });

  final bool darkMode;
  final int pageSize;
  final List<String> nationalities;

  Settings copyWith({
    bool? darkMode,
    int? pageSize,
    List<String>? nationalities,
  }) =>
      Settings(
        darkMode: darkMode ?? this.darkMode,
        pageSize: pageSize ?? this.pageSize,
        nationalities: nationalities ?? this.nationalities,
      );
}

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(SettingsStore store)
      : _store = store,
        super(_read(store));

  final SettingsStore _store;

  static Settings _read(SettingsStore store) => Settings(
        darkMode: store.darkMode,
        pageSize: store.pageSize,
        nationalities: store.nationalities,
      );

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    if (!isClosed) emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    if (!isClosed) emit(state.copyWith(pageSize: value));
  }

  Future<void> toggleNationality(String code) async {
    final next = [...state.nationalities];
    if (!next.remove(code)) next.add(code);
    await _store.setNationalities(next);
    if (!isClosed) emit(state.copyWith(nationalities: next));
  }

  Future<void> reset() async {
    await _store.reset();
    if (!isClosed) emit(_read(_store));
  }
}
