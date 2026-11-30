import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

void main() {
  test('an error body with status 200 throws ApiException', () async {
    final api = PeopleApi(
      client: MockClient((request) async => http.Response('{"error": "down"}', 200)),
    );
    await expectLater(
      api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>()),
    );
  });
}
