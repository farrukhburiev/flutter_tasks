import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

void main() {
  test('fixture gives three people with String postcodes and double coordinates',
      () {
    final json = jsonDecode(File('test/fixtures/people.json').readAsStringSync())
        as Map<String, dynamic>;
    final page = PeoplePage.fromJson(json);
    expect(page.people, hasLength(3));
    for (final person in page.people) {
      expect(person.uuid, isNotEmpty);
      expect(person.postcode, isA<String>());
      expect(person.latitude, isA<double>());
      expect(person.longitude, isA<double>());
    }
  });

  test('numeric postcode and null id value do not crash', () {
    final person = Person.fromJson({
      'name': {'title': 'Ms', 'first': 'Eva', 'last': 'Stone'},
      'location': {
        'city': 'Austin',
        'country': 'United States',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': 134.8719},
      },
      'email': 'eva.stone@example.com',
      'login': {'uuid': 'uuid-1'},
      'dob': {'date': '1990-01-01T00:00:00.000Z', 'age': 36},
      'phone': '555-0100',
      'id': {'name': 'SSN', 'value': null},
      'picture': {'large': 'l.jpg', 'medium': 'm.jpg', 'thumbnail': 't.jpg'},
      'nat': 'US',
    });
    expect(person.postcode, '12345');
    expect(person.latitude, -69.8246);
    expect(person.longitude, 134.8719);
    expect(person.idValue, isNull);
  });
}
