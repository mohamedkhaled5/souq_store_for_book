import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:souq_store/data/auth_api.dart';
import 'package:souq_store/state/auth_store.dart';

AuthApi apiAnswering(int status, String body) {
  final client = MockClient((request) async {
    expect(request.url.toString(), 'https://shop.example/api/auth/login');
    expect(request.headers['content-type'], contains('application/json'));
    return http.Response(
      body,
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return AuthApi(client: client, baseUrl: 'https://shop.example/api');
}

void main() {
  group('AuthApi', () {
    test('a good login returns the token', () async {
      final api = apiAnswering(
        200,
        jsonEncode({'token': 'abc123', 'expiresIn': 3600}),
      );

      final session = await api.signIn(email: 'a@b.com', password: 'secret1');

      expect(session.token, 'abc123');
      expect(session.expiresInSeconds, 3600);
    });

    test('401 becomes an AuthException with a readable message', () async {
      final api = apiAnswering(401, '{"error":"bad credentials"}');

      expect(
        () => api.signIn(email: 'a@b.com', password: 'wrong'),
        throwsA(
          isA<AuthException>().having(
            (e) => e.message,
            'message',
            contains('غير صحيحة'),
          ),
        ),
      );
    });

    test('a 200 without a token is refused, not accepted silently', () async {
      final api = apiAnswering(200, '{"user":{"id":1}}');

      expect(
        () => api.signIn(email: 'a@b.com', password: 'x'),
        throwsA(isA<AuthException>()),
      );
    });
  });

  group('AuthStore', () {
    test('signIn stores the token and clears the error', () async {
      final store = AuthStore(
        api: apiAnswering(200, jsonEncode({'token': 'tok', 'expiresIn': 60})),
      );

      final ok = await store.signIn(email: 'a@b.com', password: 'secret1');

      expect(ok, isTrue);
      expect(store.isSignedIn, isTrue);
      expect(store.token, 'tok');
      expect(store.error, isNull);
      expect(store.busy, isFalse);
    });

    test('a refused login keeps the user out and shows the reason', () async {
      final store = AuthStore(api: apiAnswering(401, '{}'));

      final ok = await store.signIn(email: 'a@b.com', password: 'nope');

      expect(ok, isFalse);
      expect(store.isSignedIn, isFalse);
      expect(store.error, isNotNull);
    });

    test('signOut clears the token and notifies', () async {
      final store = AuthStore(
        api: apiAnswering(200, jsonEncode({'token': 'tok', 'expiresIn': 60})),
      );
      await store.signIn(email: 'a@b.com', password: 'secret1');
      var notifications = 0;
      store.addListener(() => notifications++);

      store.signOut();

      expect(store.isSignedIn, isFalse);
      expect(notifications, 1);
    });
  });
}
