import 'package:flutter_test/flutter_test.dart';
import 'package:pet_finder/models/cat.dart';

void main() {
  group('Cat Model Tests', () {
    test('should create Cat instance with required fields', () {
      const name = 'Persian';
      const imperial = '7 - 12';
      const origin = 'Iran';
      const referenceImageId = 'test123';

      final cat = Cat(
        name: name,
        imperial: imperial,
        origin: origin,
        referenceImageId: referenceImageId,
      );

      expect(cat.name, equals(name));
      expect(cat.imperial, equals(imperial));
      expect(cat.origin, equals(origin));
      expect(cat.referenceImageId, equals(referenceImageId));
      expect(cat.isFavorite, equals(false));
    });

    test('should create Cat instance with favorite status', () {
      final cat = Cat(
        name: 'Persian',
        imperial: '7 - 12',
        origin: 'Iran',
        referenceImageId: 'test123',
        isFavorite: true,
      );

      expect(cat.isFavorite, equals(true));
    });

    test('should create Cat from JSON correctly', () {
      final json = {
        'name': 'Siamese',
        'weight': {'imperial': '8 - 12'},
        'origin': 'Thailand',
        'reference_image_id': 'siamese123',
        'isFavorite': true,
      };

      final cat = Cat.fromJson(json);

      expect(cat.name, equals('Siamese'));
      expect(cat.imperial, equals('8 - 12'));
      expect(cat.origin, equals('Thailand'));
      expect(cat.referenceImageId, equals('siamese123'));
      expect(cat.isFavorite, equals(true));
    });

    test('should handle missing fields in JSON gracefully', () {
      final json = <String, dynamic>{};

      final cat = Cat.fromJson(json);

      expect(cat.name, equals(''));
      expect(cat.imperial, equals(''));
      expect(cat.origin, equals(''));
      expect(cat.referenceImageId, equals(''));
      expect(cat.isFavorite, equals(false));
    });

    test('should convert Cat to JSON correctly', () {
      final cat = Cat(
        name: 'Maine Coon',
        imperial: '10 - 18',
        origin: 'United States',
        referenceImageId: 'maine123',
        isFavorite: true,
      );

      final json = cat.toJson();

      expect(json['name'], equals('Maine Coon'));
      expect(json['imperial'], equals('10 - 18'));
      expect(json['origin'], equals('United States'));
      expect(json['reference_image_id'], equals('maine123'));
      expect(json['isFavorite'], equals(true));
    });

    test('should copy Cat with new values using copyWith', () {
      final originalCat = Cat(
        name: 'Bengal',
        imperial: '8 - 15',
        origin: 'United States',
        referenceImageId: 'bengal123',
        isFavorite: false,
      );

      final copiedCat = originalCat.copyWith(
        name: 'New Bengal',
        isFavorite: true,
      );

      expect(copiedCat.name, equals('New Bengal'));
      expect(copiedCat.imperial, equals('8 - 15')); // Unchanged
      expect(copiedCat.origin, equals('United States')); // Unchanged
      expect(copiedCat.referenceImageId, equals('bengal123')); // Unchanged
      expect(copiedCat.isFavorite, equals(true)); // Changed
    });

    test('should copy Cat without changes when no parameters provided', () {
      final originalCat = Cat(
        name: 'Ragdoll',
        imperial: '10 - 20',
        origin: 'United States',
        referenceImageId: 'ragdoll123',
        isFavorite: true,
      );

      final copiedCat = originalCat.copyWith();

      expect(copiedCat.name, equals(originalCat.name));
      expect(copiedCat.imperial, equals(originalCat.imperial));
      expect(copiedCat.origin, equals(originalCat.origin));
      expect(copiedCat.referenceImageId, equals(originalCat.referenceImageId));
      expect(copiedCat.isFavorite, equals(originalCat.isFavorite));
    });
  });
}
