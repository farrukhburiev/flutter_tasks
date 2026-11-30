import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SettingsStore store;
  late String fixture;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = SettingsStore(await SharedPreferences.getInstance());
    fixture = File('test/fixtures/people.json').readAsStringSync();
  });

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading and then loaded',
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient(
          (request) async => http.Response.bytes(
            utf8.encode(fixture),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      ),
      store,
    ),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );
}
