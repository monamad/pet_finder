import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:pet_finder/data/api_calls.dart';
import 'package:pet_finder/models/cat.dart';

import 'api_calls_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  group('ApiCalls Tests', () {
    late MockClient mockClient;

    setUp(() {
      mockClient = MockClient();
      ApiCalls.setClient(mockClient);
    });

    tearDown(() {
      ApiCalls.resetClient();
    });

    test('should have correct base URL', () {
      const expectedUrl = 'https://api.thecatapi.com/v1';

      expect(ApiCalls.baseUrl, equals(expectedUrl));
    });

    test('should return list of cats when API call is successful', () async {
      const mockResponse = '''
      [
        {
          "name": "Abyssinian",
          "weight": {"imperial": "7 - 10"},
          "origin": "Egypt",
          "reference_image_id": "0XYvRd7oD"
        },
        {
          "name": "Aegean",
          "weight": {"imperial": "7 - 10"},
          "origin": "Greece",
          "reference_image_id": "ozEvzdVM-"
        }
      ]
      ''';

      when(
        mockClient.get(
          Uri.parse('https://api.thecatapi.com/v1/breeds'),
          headers: {'Content-Type': 'application/json'},
        ),
      ).thenAnswer((_) async => http.Response(mockResponse, 200));

      final cats = await ApiCalls.getCatBreeds();

      expect(cats, isA<List<Cat>>());
      expect(cats.length, equals(2));
      expect(cats[0].name, equals('Abyssinian'));
      expect(cats[0].origin, equals('Egypt'));
      expect(cats[1].name, equals('Aegean'));
      expect(cats[1].origin, equals('Greece'));
    });

    test('should throw exception when API returns error status code', () async {
      when(
        mockClient.get(
          Uri.parse('https://api.thecatapi.com/v1/breeds'),
          headers: {'Content-Type': 'application/json'},
        ),
      ).thenAnswer((_) async => http.Response('Not Found', 404));

      expect(
        () async => await ApiCalls.getCatBreeds(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Failed to load cat breeds: 404'),
          ),
        ),
      );
    });

    test('should throw exception when network error occurs', () async {
      when(
        mockClient.get(
          Uri.parse('https://api.thecatapi.com/v1/breeds'),
          headers: {'Content-Type': 'application/json'},
        ),
      ).thenThrow(Exception('Network error'));

      expect(
        () async => await ApiCalls.getCatBreeds(),
        throwsA(
          isA<Exception>().having(
            (e) => e.toString(),
            'message',
            contains('Error fetching cat breeds'),
          ),
        ),
      );
    });

    test('should handle empty API response', () async {
      const mockResponse = '[]';

      when(
        mockClient.get(
          Uri.parse('https://api.thecatapi.com/v1/breeds'),
          headers: {'Content-Type': 'application/json'},
        ),
      ).thenAnswer((_) async => http.Response(mockResponse, 200));

      final cats = await ApiCalls.getCatBreeds();

      expect(cats, isA<List<Cat>>());
      expect(cats, isEmpty);
    });

    test('should handle malformed JSON response', () async {
      const mockResponse = 'invalid json';

      when(
        mockClient.get(
          Uri.parse('https://api.thecatapi.com/v1/breeds'),
          headers: {'Content-Type': 'application/json'},
        ),
      ).thenAnswer((_) async => http.Response(mockResponse, 200));

      expect(
        () async => await ApiCalls.getCatBreeds(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
