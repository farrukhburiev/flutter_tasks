import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';
  static const _unreadable = 'The server sent data the app could not read.';

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': _fields,
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    final json = await _get(uri);
    try {
      return PeoplePage.fromJson(json);
    } on TypeError {
      throw const ApiException(_unreadable);
    } on FormatException {
      throw const ApiException(_unreadable);
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw ApiException(
          'The server answered with status ${response.statusCode}. Please try again later.',
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException(_unreadable);
      }
      if (decoded['error'] case final String message) {
        throw ApiException(message);
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to answer. Check your connection and try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not reach the server. Check your internet connection.',
      );
    } on FormatException {
      throw const ApiException(_unreadable);
    }
  }

  void close() => _client.close();
}
