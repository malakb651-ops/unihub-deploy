import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:unihub_kiosk/core/network/api_client.dart';
import 'package:unihub_kiosk/core/errors/api_exception.dart';

void main() {
  group('ApiClient', () {
    test('GET sends request and decodes JSON response', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.path, '/api/health');
          expect(request.url.queryParameters, {'source': 'kiosk'});

          return http.Response('{"status":"ok"}', 200);
        }),
      );

      addTearDown(api.close);

      final result = await api.get(
        'health',
        queryParameters: {'source': 'kiosk'},
      );

      expect(result, {'status': 'ok'});
    });

    test('POST sends JSON body', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.body, '{"studentId":"12345"}');

          return http.Response('{"accepted":true}', 201);
        }),
      );

      addTearDown(api.close);

      final result = await api.post('students', body: {'studentId': '12345'});

      expect(result, {'accepted': true});
    });

    test('handles HTTP error responses', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          return http.Response('{"message":"Unauthorized"}', 401);
        }),
      );

      addTearDown(api.close);

      await expectLater(
        api.get('private'),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having((error) => error.message, 'message', 'Unauthorized'),
        ),
      );
    });

    test('sends custom headers', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer test-token');
          return http.Response('{"ok":true}', 200);
        }),
      );

      addTearDown(api.close);

      final result = await api.get(
        'private',
        headers: {'Authorization': 'Bearer test-token'},
      );

      expect(result, {'ok': true});
    });

    test('handles empty responses', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          return http.Response('', 200);
        }),
      );

      addTearDown(api.close);

      final result = await api.get('empty');

      expect(result, isNull);
    });

    test('handles plain text responses', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        client: MockClient((request) async {
          return http.Response('Server is ready', 200);
        }),
      );

      addTearDown(api.close);

      final result = await api.get('status');

      expect(result, 'Server is ready');
    });

    test('handles request timeout', () async {
      final api = ApiClient(
        baseUri: Uri.parse('https://example.test/api/'),
        timeout: const Duration(milliseconds: 10),
        client: MockClient((request) async {
          await Future.delayed(const Duration(milliseconds: 100));
          return http.Response('{"status":"ok"}', 200);
        }),
      );

      addTearDown(api.close);

      await expectLater(
        api.get('slow'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'The request timed out.',
          ),
        ),
      );
    });
  });
}
