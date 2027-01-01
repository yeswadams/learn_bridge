import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:learn_bridge/core/config/api_config.dart';
import 'package:learn_bridge/core/network/api_client.dart';
import 'package:learn_bridge/core/network/api_exception.dart';

void main() {
  group('ApiClient', () {
    late ApiClient apiClient;

    tearDown(() {
      apiClient.close();
    });

    test('returns decoded JSON for a successful response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode({'message': 'Success'}), 200);
      });

      apiClient = ApiClient(
        config: ApiConfig(baseUrl: Uri.parse('http://localhost:4010')),
        httpClient: mockClient,
      );

      final result = await apiClient.get('/health');

      expect(result, {'message': 'Success'});
    });

    test('returns null for an empty successful response', () async {
      final mockClient = MockClient((request) async {
        return http.Response('', 204);
      });

      apiClient = ApiClient(
        config: ApiConfig(baseUrl: Uri.parse('http://localhost:4010')),
        httpClient: mockClient,
      );

      final result = await apiClient.delete('/users/me');

      expect(result, isNull);
    });
    test('constructs the request URI correctly', () async {
      Uri? capturedUri;

      final mockClient = MockClient((request) async {
        capturedUri = request.url;
        return http.Response('{}', 200);
      });

      apiClient = ApiClient(
        config: ApiConfig(baseUrl: Uri.parse('http://localhost:5000/v1')),
        httpClient: mockClient,
      );

      await apiClient.get(
        '/courses',
        queryParameters: {'page': '2', 'limit': '10'},
      );
      expect(capturedUri?.path, '/v1/courses');
      expect(capturedUri?.queryParameters, {'page': '2', 'limit': '10'});
    });

    test('throws ApiException for an unsuccessful response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'message': 'Invalid credentials',
            'errors': {'email': 'Invalid email or password'},
          }),
          401,
        );
      });

      apiClient = ApiClient(
        config: ApiConfig(baseUrl: Uri.parse('http://localhost:4010')),
        httpClient: mockClient,
      );

      expect(
        () => apiClient.post(
          '/auth/login',
          body: {
            'email': 'student@learnbridge.com',
            'password': 'wrong-password',
          },
        ),
        throwsA(
          isA<ApiException>()
              .having((error) => error.statusCode, 'statusCode', 401)
              .having(
                (error) => error.message,
                'message',
                'Invalid credentials',
              ),
        ),
      );
    });

    test('throws a parsing exception for malformed successful JSON', () async {
      final mockClient = MockClient((request) async {
        return http.Response('not-valid-json', 200);
      });

      apiClient = ApiClient(
        config: ApiConfig(baseUrl: Uri.parse('http://localhost:4010')),
        httpClient: mockClient,
      );

      expect(
        () => apiClient.get('/health'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.type,
            'type',
            ApiExceptionType.parsing,
          ),
        ),
      );
    });

    test('throws a timeout exception when the request exceeds timeout', () async {
      final mockClient = MockClient((request) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return http.Response('{}', 200);
      });

      apiClient = ApiClient(
          config: ApiConfig(
              baseUrl: Uri.parse('http://localhost:4010'),
          ),
          httpClient: mockClient,
          timeout: const Duration(milliseconds: 10),
      );

      expect(
          () => apiClient.get('/health'),
        throwsA(
          isA<ApiException>().having(
              (error) => error.type,
              'type',
              ApiExceptionType.timeout,
          )
        )
      );
    });

    test('doe not close an injected HTTP client', () async {
      final mockClient = MockClient((request) async {
        return http.Response('{}', 200);
      });

      apiClient = ApiClient(
          config: ApiConfig(
              baseUrl: Uri.parse('http://localhost:4010'),
          ),
          httpClient: mockClient
      );

      apiClient.close();

      final response = await mockClient.get(
        Uri.parse('http://localhost:4010/health'),
      );

      expect(response.statusCode, 200);

      mockClient.close();
    });
  });
}
