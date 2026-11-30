import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());
    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
    final seed = store.seed;
    expect(seed, isNotEmpty);
    expect(store.seed, seed);
  });

  test('saved values are read back by a second store', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setDarkMode(true);
    await first.setPageSize(50);
    await first.setNationalities(['us', 'gb']);
    await first.setSeed('lab12');

    final second = SettingsStore(await SharedPreferences.getInstance());
    expect(second.darkMode, isTrue);
    expect(second.pageSize, 50);
    expect(second.nationalities, ['us', 'gb']);
    expect(second.seed, 'lab12');

    await second.reset();
    expect(second.pageSize, 20);
    expect(second.nationalities, isEmpty);
  });
}
